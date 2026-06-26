import '../models/chunk_data.dart';
import '../models/risk_score.dart';
import '../models/fraud_flags.dart';
import 'tier1_physical_impossibility.dart';
import 'tier2_machine_regularity.dart';
import 'tier3_temporal_anomalies.dart';
import 'tier4_cross_modal.dart';
import 'tier5_spectral_analysis.dart';

/// Algorithm version for tracking computation changes.
const String kFraudEngineVersion = '1.0.0';

/// Composite fraud detection engine combining all 5 tiers.
///
/// CRITICAL: This engine produces risk scores for ANALYSIS ONLY.
/// No data may ever be deleted or excluded based on the score.
/// Raw data must always be preserved in the unmarked collection.
class FraudEngine {
  FraudEngine._();

  /// Analyze a full day of chunks and produce a marked chunk for each.
  ///
  /// [dayChunks] must contain all chunks for a single day (up to 288).
  /// [previousDaySources] optionally provides known data sources from
  /// previous days for new-source-dominance detection.
  static List<MarkedChunk> analyzeDay(
    List<RawChunk> dayChunks, {
    Set<String>? previousDaySources,
    bool hasNightBaseline = false,
    double? basalCalorieRate,
  }) {
    if (dayChunks.isEmpty) return [];

    // Sort by chunk index for consistent processing
    final sorted = List<RawChunk>.from(dayChunks)
      ..sort((a, b) => a.chunkIndex.compareTo(b.chunkIndex));

    // Calculate daily totals for cross-chunk analysis
    final dailyTotalSteps = sorted.fold<int>(
      0,
      (sum, c) => sum + (c.rawHealthData?.totalSteps ?? 0),
    );
    final dailyTotalDistance = sorted.fold<double>(
      0,
      (sum, c) => sum + (c.rawHealthData?.totalDistanceMeters ?? 0),
    );

    // Tier 2 needs consecutive chunks
    final tier2Result = Tier2MachineRegularity.evaluate(sorted);

    // Tier 3 needs full day context
    final tier3Result = Tier3TemporalAnomalies.evaluate(
      sorted,
      hasNightBaseline: hasNightBaseline,
      previousDaySources: previousDaySources,
    );

    // Tier 4 needs full day context
    final tier4Result = Tier4CrossModal.evaluate(
      sorted,
      dailyTotalSteps: dailyTotalSteps,
      dailyTotalDistance: dailyTotalDistance,
      basalCalorieRate: basalCalorieRate,
    );

    // Tier 5 spectral analysis
    final tier5Result = Tier5SpectralAnalysis.evaluate(sorted);

    // Now create a MarkedChunk for each RawChunk
    final markedChunks = <MarkedChunk>[];

    for (final chunk in sorted) {
      // Tier 1 is per-chunk (with daily context)
      final tier1Result = Tier1PhysicalImpossibility.evaluate(
        chunk,
        dayChunks: sorted,
        dailyTotalSteps: dailyTotalSteps,
      );

      // Compute composite score
      final riskScore = RiskScore.compute(
        tier1: tier1Result.score,
        tier2: tier2Result.score,
        tier3: tier3Result.score,
        tier4: tier4Result.score,
        tier5: tier5Result.score,
        version: kFraudEngineVersion,
      );

      // Build flags
      final flags = FraudFlags(
        // Tier 1
        flagImpossibleCadence: tier1Result.impossibleCadence,
        flagBurstSteps: tier1Result.burstSteps,
        flagMarathonDuration: tier1Result.marathonDuration,
        flagExtremeVolume: tier1Result.extremeVolume,
        // Tier 2
        flagLowCadenceVariance: tier2Result.lowCadenceVariance,
        flagIdenticalRecords: tier2Result.identicalRecords,
        flagSquareWave: tier2Result.squareWave,
        flagCadenceLock: tier2Result.cadenceLock,
        // Tier 3
        flagNightActivity: tier3Result.nightActivity,
        flagLongSession: tier3Result.longSession,
        flagBackdated: tier3Result.backdated,
        flagRoundNumbers: tier3Result.roundNumbers,
        flagNewSourceDominance: tier3Result.newSourceDominance,
        // Tier 4
        flagHardwareMismatch: tier4Result.hardwareMismatch,
        flagActivityMismatch: tier4Result.activityMismatch,
        flagZeroDistance: tier4Result.zeroDistance,
        flagNoHrElevation: tier4Result.noHrElevation,
        flagNoCalorieElevation: tier4Result.noCalorieElevation,
        flagSleepOverlap: tier4Result.sleepOverlap,
        flagOvernightCharging: tier4Result.overnightCharging,
        flagVehicleSpeed: tier4Result.vehicleSpeed,
        flagFlatBarometer: tier4Result.flatBarometer,
        flagStaticGravity: tier4Result.staticGravity,
        // Tier 5
        flagFftAnomaly: tier5Result.fftAnomaly,
        flagWashingMachine: tier5Result.washingMachine,
        flagFanMotor: tier5Result.fanMotor,
        flagHandShaking: tier5Result.handShaking,
        flagVehicleVibration: tier5Result.vehicleVibration,
      );

      markedChunks.add(MarkedChunk(
        chunkId: chunk.chunkId,
        userId: chunk.userId,
        date: chunk.date,
        chunkIndex: chunk.chunkIndex,
        chunkStartTime: chunk.chunkStartTime,
        chunkEndTime: chunk.chunkEndTime,
        timezone: chunk.timezone,
        riskScore: riskScore,
        flags: flags,
        rawDataRetained: true, // ALWAYS true — NEVER delete raw data
      ));
    }

    return markedChunks;
  }

  /// Analyze a single chunk in isolation.
  ///
  /// Note: This produces less accurate results than [analyzeDay] because
  /// some checks require full-day context. Use [analyzeDay] when possible.
  static MarkedChunk analyzeSingleChunk(RawChunk chunk) {
    final tier1Result = Tier1PhysicalImpossibility.evaluate(chunk);

    final riskScore = RiskScore.compute(
      tier1: tier1Result.score,
      tier2: 0, // Requires multi-chunk context
      tier3: 0, // Requires day context
      tier4: 0, // Requires multi-modal context
      tier5: Tier5SpectralAnalysis.evaluate([chunk]).score,
      version: kFraudEngineVersion,
    );

    final flags = FraudFlags(
      flagImpossibleCadence: tier1Result.impossibleCadence,
      flagBurstSteps: tier1Result.burstSteps,
      flagMarathonDuration: tier1Result.marathonDuration,
      flagExtremeVolume: tier1Result.extremeVolume,
    );

    return MarkedChunk(
      chunkId: chunk.chunkId,
      userId: chunk.userId,
      date: chunk.date,
      chunkIndex: chunk.chunkIndex,
      chunkStartTime: chunk.chunkStartTime,
      chunkEndTime: chunk.chunkEndTime,
      timezone: chunk.timezone,
      riskScore: riskScore,
      flags: flags,
      rawDataRetained: true, // ALWAYS true
    );
  }
}
