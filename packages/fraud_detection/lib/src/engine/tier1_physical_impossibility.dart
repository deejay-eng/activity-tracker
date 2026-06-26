import '../models/chunk_data.dart';
import '../models/health_data.dart';
import '../utils/chunk_utils.dart';

/// Tier 1: Physical Impossibility Detection (max score: 50)
///
/// Detects data that is physically impossible for a human to produce:
/// - Cadence > 220 steps/min
/// - >500 steps in <15 seconds
/// - Continuous activity >24 hours with zero 5-min gaps
/// - >100,000 steps in 24 hours
class Tier1PhysicalImpossibility {
  Tier1PhysicalImpossibility._();

  /// Maximum score for this tier.
  static const int maxScore = 50;

  /// Evaluate a single chunk for physical impossibility.
  ///
  /// Returns a record with the score and individual flag states.
  static ({
    int score,
    bool impossibleCadence,
    bool burstSteps,
    bool marathonDuration,
    bool extremeVolume,
  }) evaluate(
    RawChunk chunk, {
    List<RawChunk>? dayChunks,
    int? dailyTotalSteps,
  }) {
    bool impossibleCadence = false;
    bool burstSteps = false;
    bool marathonDuration = false;
    bool extremeVolume = false;

    // Check cadence > 220 SPM
    if (chunk.rawHealthData != null && chunk.rawHealthData!.hasSteps) {
      final spm = chunk.rawHealthData!.stepsPerMinute;
      if (spm > 220) {
        impossibleCadence = true;
      }

      // Also check individual health records for burst detection
      for (final record in chunk.rawHealthData!.rawRecords) {
        if (record.type == 'STEPS') {
          final durationSeconds =
              record.endTime.difference(record.startTime).inSeconds;
          if (durationSeconds > 0 && durationSeconds < 15 && record.value > 500) {
            burstSteps = true;
          }
          // Check per-record cadence
          final durationMinutes = durationSeconds / 60.0;
          if (durationMinutes > 0) {
            final recordSpm = record.value / durationMinutes;
            if (recordSpm > 220) {
              impossibleCadence = true;
            }
          }
        }
      }
    }

    // Check for marathon duration (>24h continuous with zero 5-min gaps)
    if (dayChunks != null) {
      marathonDuration = _checkMarathonDuration(dayChunks);
    }

    // Check extreme volume (>100,000 steps/day)
    if (dailyTotalSteps != null && dailyTotalSteps > 100000) {
      extremeVolume = true;
    } else if (dayChunks != null) {
      final total = _calculateDailySteps(dayChunks);
      if (total > 100000) {
        extremeVolume = true;
      }
    }

    // Any single trigger maxes out the tier
    final triggered =
        impossibleCadence || burstSteps || marathonDuration || extremeVolume;

    return (
      score: triggered ? maxScore : 0,
      impossibleCadence: impossibleCadence,
      burstSteps: burstSteps,
      marathonDuration: marathonDuration,
      extremeVolume: extremeVolume,
    );
  }

  /// Checks if there are >24 hours of continuous activity with zero 5-min gaps.
  static bool _checkMarathonDuration(List<RawChunk> dayChunks) {
    // Count consecutive chunks with steps
    int maxConsecutive = 0;
    int current = 0;

    // Sort by chunk index
    final sorted = List<RawChunk>.from(dayChunks)
      ..sort((a, b) => a.chunkIndex.compareTo(b.chunkIndex));

    for (final chunk in sorted) {
      if (chunk.rawHealthData != null && chunk.rawHealthData!.totalSteps > 0) {
        current++;
        if (current > maxConsecutive) maxConsecutive = current;
      } else {
        current = 0;
      }
    }

    // 288 consecutive 5-min chunks = 24 hours (all chunks in a day have steps)
    return maxConsecutive >= ChunkUtils.chunksPerDay;
  }

  /// Calculates total daily steps from all chunks.
  static int _calculateDailySteps(List<RawChunk> dayChunks) {
    int total = 0;
    for (final chunk in dayChunks) {
      total += chunk.rawHealthData?.totalSteps ?? 0;
    }
    return total;
  }
}
