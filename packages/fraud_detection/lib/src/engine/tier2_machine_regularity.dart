import '../models/chunk_data.dart';
import '../utils/statistics_utils.dart';

/// Tier 2: Machine-Like Regularity Detection (max score: 30)
///
/// Detects patterns that are unnaturally regular, suggesting automation:
/// - Cadence CV < 3% across ≥10 consecutive records spanning >20 min
/// - ≥20 consecutive records with identical step counts
/// - Perfect square-wave pattern (steps flip between 0 and X)
/// - Cadence locked to narrow band (e.g., 100-102 SPM) for >3 hours
class Tier2MachineRegularity {
  Tier2MachineRegularity._();

  /// Maximum score for this tier.
  static const int maxScore = 30;

  /// Evaluate chunks for machine-like regularity patterns.
  ///
  /// Requires multiple consecutive chunks for meaningful analysis.
  static ({
    int score,
    bool lowCadenceVariance,
    bool identicalRecords,
    bool squareWave,
    bool cadenceLock,
  }) evaluate(List<RawChunk> chunks) {
    bool lowCadenceVariance = false;
    bool identicalRecords = false;
    bool squareWave = false;
    bool cadenceLock = false;

    if (chunks.isEmpty) {
      return (
        score: 0,
        lowCadenceVariance: false,
        identicalRecords: false,
        squareWave: false,
        cadenceLock: false,
      );
    }

    // Sort by chunk index
    final sorted = List<RawChunk>.from(chunks)
      ..sort((a, b) => a.chunkIndex.compareTo(b.chunkIndex));

    // Extract step counts and cadences from chunks
    final stepCounts = <int>[];
    final cadences = <double>[];

    for (final chunk in sorted) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      stepCounts.add(steps);
      cadences.add(chunk.rawHealthData?.stepsPerMinute ?? 0);
    }

    // Check: Cadence CV < 3% across ≥10 consecutive records spanning >20 min
    lowCadenceVariance = _checkLowCadenceVariance(cadences);

    // Check: ≥20 consecutive records with identical step counts
    identicalRecords = _checkIdenticalRecords(stepCounts);

    // Check: Perfect square-wave pattern
    squareWave = StatisticsUtils.isSquareWave(stepCounts);

    // Check: Cadence locked to narrow band for >3 hours (36 chunks)
    cadenceLock = _checkCadenceLock(cadences);

    final triggered =
        lowCadenceVariance || identicalRecords || squareWave || cadenceLock;

    return (
      score: triggered ? maxScore : 0,
      lowCadenceVariance: lowCadenceVariance,
      identicalRecords: identicalRecords,
      squareWave: squareWave,
      cadenceLock: cadenceLock,
    );
  }

  /// Check if cadence CV < 3% across ≥10 consecutive records spanning >20 min.
  ///
  /// 20 minutes = 4 chunks of 5 minutes each.
  static bool _checkLowCadenceVariance(List<double> cadences) {
    // Need at least 4 consecutive chunks with non-zero cadence
    const minConsecutive = 4; // 20 minutes

    int runStart = -1;
    for (int i = 0; i < cadences.length; i++) {
      if (cadences[i] > 0) {
        if (runStart == -1) runStart = i;

        final runLength = i - runStart + 1;
        if (runLength >= minConsecutive) {
          // Check CV for this window
          final window = cadences.sublist(runStart, i + 1);
          final cv = StatisticsUtils.coefficientOfVariation(window);
          if (cv < 3.0 && cv >= 0) {
            return true;
          }
        }
      } else {
        runStart = -1;
      }
    }

    return false;
  }

  /// Check for ≥20 consecutive identical step counts.
  static bool _checkIdenticalRecords(List<int> stepCounts) {
    // Filter non-zero counts (consecutive zeros are normal when sleeping)
    return StatisticsUtils.maxConsecutiveIdentical(
          stepCounts.where((s) => s > 0).toList(),
        ) >=
        20;
  }

  /// Check if cadence is locked to a narrow band (±2 SPM) for >3 hours.
  ///
  /// 3 hours = 36 chunks of 5 minutes each.
  static bool _checkCadenceLock(List<double> cadences) {
    const minConsecutive = 36; // 3 hours

    // Sliding window of non-zero cadences
    int runStart = -1;
    for (int i = 0; i < cadences.length; i++) {
      if (cadences[i] > 0) {
        if (runStart == -1) runStart = i;

        final runLength = i - runStart + 1;
        if (runLength >= minConsecutive) {
          final window = cadences.sublist(runStart, i + 1);
          if (StatisticsUtils.isNarrowBand(window, bandwidth: 2.0)) {
            return true;
          }
        }
      } else {
        runStart = -1;
      }
    }

    return false;
  }
}
