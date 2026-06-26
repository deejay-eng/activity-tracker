/// Utility functions for 5-minute chunk operations.
class ChunkUtils {
  ChunkUtils._();

  /// Total number of chunks per day (288 = 24 * 60 / 5).
  static const int chunksPerDay = 288;

  /// Duration of each chunk in minutes.
  static const int chunkDurationMinutes = 5;

  /// Calculates the chunk index (0-287) for a given timestamp.
  static int chunkIndexFromTime(DateTime time) {
    final minutesSinceMidnight = time.hour * 60 + time.minute;
    return minutesSinceMidnight ~/ chunkDurationMinutes;
  }

  /// Calculates the start time of a chunk for a given date and index.
  static DateTime chunkStartTime(DateTime date, int chunkIndex) {
    final minutes = chunkIndex * chunkDurationMinutes;
    return DateTime(date.year, date.month, date.day, minutes ~/ 60, minutes % 60);
  }

  /// Calculates the end time of a chunk for a given date and index.
  static DateTime chunkEndTime(DateTime date, int chunkIndex) {
    final minutes = (chunkIndex + 1) * chunkDurationMinutes;
    if (minutes >= 24 * 60) {
      // Next day at 00:00
      return DateTime(date.year, date.month, date.day).add(
        const Duration(days: 1),
      );
    }
    return DateTime(date.year, date.month, date.day, minutes ~/ 60, minutes % 60);
  }

  /// Returns the date string (YYYY-MM-DD) for a given DateTime.
  static String dateString(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }

  /// Generates all 288 chunk boundaries for a given date.
  ///
  /// Returns a list of (startTime, endTime, chunkIndex) tuples.
  static List<({DateTime start, DateTime end, int index})> allChunkBoundaries(
    DateTime date,
  ) {
    final boundaries = <({DateTime start, DateTime end, int index})>[];
    for (int i = 0; i < chunksPerDay; i++) {
      boundaries.add((
        start: chunkStartTime(date, i),
        end: chunkEndTime(date, i),
        index: i,
      ));
    }
    return boundaries;
  }

  /// Checks if a given time falls within the night hours (2-5 AM).
  ///
  /// Used by Tier 3 for night activity detection.
  static bool isNightHours(DateTime time) {
    return time.hour >= 2 && time.hour < 5;
  }

  /// Checks if a chunk index falls within the night hours (2-5 AM).
  ///
  /// Night chunks: indices 24-59 (02:00-04:55).
  static bool isNightChunkIndex(int chunkIndex) {
    return chunkIndex >= 24 && chunkIndex < 60;
  }

  /// Returns the human-readable time range for a chunk index.
  ///
  /// Example: chunkIndex 0 → "00:00 - 00:05"
  static String chunkTimeRange(int chunkIndex) {
    final startMinutes = chunkIndex * chunkDurationMinutes;
    final endMinutes = (chunkIndex + 1) * chunkDurationMinutes;

    final startHour = (startMinutes ~/ 60) % 24;
    final startMin = startMinutes % 60;
    final endHour = (endMinutes ~/ 60) % 24;
    final endMin = endMinutes % 60;

    return '${startHour.toString().padLeft(2, '0')}:'
        '${startMin.toString().padLeft(2, '0')} - '
        '${endHour.toString().padLeft(2, '0')}:'
        '${endMin.toString().padLeft(2, '0')}';
  }
}
