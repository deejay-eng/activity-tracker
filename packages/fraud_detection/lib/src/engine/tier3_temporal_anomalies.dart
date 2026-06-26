import '../models/chunk_data.dart';
import '../utils/chunk_utils.dart';
import '../utils/statistics_utils.dart';

/// Tier 3: Temporal/Behavioral Anomaly Detection (max score: 15)
///
/// Detects suspicious timing and behavioral patterns:
/// - >5,000 steps between 2-5 AM without night-activity baseline
/// - >4 hours continuous activity with >30,000 steps
/// - lastModifiedTime >24 hours after endTime
/// - Round-number bias (counts ending in 00/50 with exact durations)
/// - New dataOrigin contributing >60% of daily steps on first appearance
class Tier3TemporalAnomalies {
  Tier3TemporalAnomalies._();

  /// Maximum score for this tier.
  static const int maxScore = 15;

  /// Evaluate chunks for temporal and behavioral anomalies.
  static ({
    int score,
    bool nightActivity,
    bool longSession,
    bool backdated,
    bool roundNumbers,
    bool newSourceDominance,
  }) evaluate(
    List<RawChunk> dayChunks, {
    bool hasNightBaseline = false,
    Set<String>? previousDaySources,
  }) {
    bool nightActivity = false;
    bool longSession = false;
    bool backdated = false;
    bool roundNumbers = false;
    bool newSourceDominance = false;

    if (dayChunks.isEmpty) {
      return (
        score: 0,
        nightActivity: false,
        longSession: false,
        backdated: false,
        roundNumbers: false,
        newSourceDominance: false,
      );
    }

    final sorted = List<RawChunk>.from(dayChunks)
      ..sort((a, b) => a.chunkIndex.compareTo(b.chunkIndex));

    // Check night activity (>5,000 steps between 2-5 AM)
    nightActivity = _checkNightActivity(sorted, hasNightBaseline);

    // Check long sessions (>4 hours continuous with >30,000 steps)
    longSession = _checkLongSession(sorted);

    // Check backdated records
    backdated = _checkBackdated(sorted);

    // Check round number bias
    roundNumbers = _checkRoundNumbers(sorted);

    // Check new source dominance
    newSourceDominance = _checkNewSourceDominance(sorted, previousDaySources);

    final triggered = nightActivity ||
        longSession ||
        backdated ||
        roundNumbers ||
        newSourceDominance;

    return (
      score: triggered ? maxScore : 0,
      nightActivity: nightActivity,
      longSession: longSession,
      backdated: backdated,
      roundNumbers: roundNumbers,
      newSourceDominance: newSourceDominance,
    );
  }

  /// Check for >5,000 steps during 2-5 AM without night-activity baseline.
  static bool _checkNightActivity(
    List<RawChunk> chunks,
    bool hasNightBaseline,
  ) {
    if (hasNightBaseline) return false; // User has established night patterns

    int nightSteps = 0;
    for (final chunk in chunks) {
      if (ChunkUtils.isNightChunkIndex(chunk.chunkIndex)) {
        nightSteps += chunk.rawHealthData?.totalSteps ?? 0;
      }
    }

    return nightSteps > 5000;
  }

  /// Check for >4 hours continuous activity with >30,000 steps.
  ///
  /// 4 hours = 48 chunks of 5 minutes each.
  static bool _checkLongSession(List<RawChunk> chunks) {
    const minConsecutive = 48; // 4 hours
    const minSteps = 30000;

    int consecutiveActive = 0;
    int sessionSteps = 0;

    for (final chunk in chunks) {
      final steps = chunk.rawHealthData?.totalSteps ?? 0;
      if (steps > 0) {
        consecutiveActive++;
        sessionSteps += steps;

        if (consecutiveActive >= minConsecutive && sessionSteps > minSteps) {
          return true;
        }
      } else {
        consecutiveActive = 0;
        sessionSteps = 0;
      }
    }

    return false;
  }

  /// Check for backdated records (lastModifiedTime >24h after endTime).
  static bool _checkBackdated(List<RawChunk> chunks) {
    for (final chunk in chunks) {
      if (chunk.rawHealthData == null) continue;

      for (final record in chunk.rawHealthData!.rawRecords) {
        if (record.lastModifiedTime != null) {
          final delay = record.lastModifiedTime!.difference(record.endTime);
          if (delay.inHours > 24) {
            return true;
          }
        }
      }
    }

    return false;
  }

  /// Check for round-number bias (counts ending in 00/50 with exact durations).
  static bool _checkRoundNumbers(List<RawChunk> chunks) {
    int roundCount = 0;
    int totalRecords = 0;

    for (final chunk in chunks) {
      if (chunk.rawHealthData == null) continue;

      for (final record in chunk.rawHealthData!.rawRecords) {
        if (record.type == 'STEPS' && record.value > 0) {
          totalRecords++;
          if (StatisticsUtils.isRoundNumber(record.value.toInt())) {
            // Also check if duration is suspiciously exact (in minutes)
            final durationSeconds =
                record.endTime.difference(record.startTime).inSeconds;
            if (durationSeconds > 0 && durationSeconds % 60 == 0) {
              roundCount++;
            }
          }
        }
      }
    }

    // Flag if >50% of records have round numbers with exact durations
    return totalRecords > 4 && roundCount > totalRecords * 0.5;
  }

  /// Check if a new data source contributes >60% of daily steps on first day.
  static bool _checkNewSourceDominance(
    List<RawChunk> chunks,
    Set<String>? previousDaySources,
  ) {
    if (previousDaySources == null) return false;

    // Collect per-source step counts
    final sourceSteps = <String, int>{};
    int totalSteps = 0;

    for (final chunk in chunks) {
      if (chunk.rawHealthData == null) continue;

      for (final record in chunk.rawHealthData!.rawRecords) {
        if (record.type == 'STEPS' && record.sourceApp != null) {
          sourceSteps[record.sourceApp!] =
              (sourceSteps[record.sourceApp!] ?? 0) + record.value.toInt();
          totalSteps += record.value.toInt();
        }
      }
    }

    if (totalSteps == 0) return false;

    // Check if any new source contributes >60%
    for (final entry in sourceSteps.entries) {
      if (!previousDaySources.contains(entry.key)) {
        if (entry.value / totalSteps > 0.6) {
          return true;
        }
      }
    }

    return false;
  }
}
