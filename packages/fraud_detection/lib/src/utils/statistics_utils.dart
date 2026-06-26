import 'dart:math';

/// Statistical utility functions for fraud detection.
class StatisticsUtils {
  StatisticsUtils._();

  /// Calculates the mean of a list of values.
  static double mean(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  /// Calculates the standard deviation of a list of values.
  static double standardDeviation(List<double> values) {
    if (values.length < 2) return 0;
    final avg = mean(values);
    final sumSquaredDiffs =
        values.fold<double>(0, (sum, v) => sum + pow(v - avg, 2));
    return sqrt(sumSquaredDiffs / (values.length - 1));
  }

  /// Calculates the coefficient of variation (CV) as a percentage.
  /// CV = (std / mean) * 100
  static double coefficientOfVariation(List<double> values) {
    if (values.isEmpty) return 0;
    final avg = mean(values);
    if (avg == 0) return 0;
    return (standardDeviation(values) / avg) * 100;
  }

  /// Calculates the median of a sorted list.
  static double median(List<double> values) {
    if (values.isEmpty) return 0;
    final sorted = List<double>.from(values)..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return (sorted[mid - 1] + sorted[mid]) / 2;
  }

  /// Counts consecutive identical values in a list.
  /// Returns the maximum run length.
  static int maxConsecutiveIdentical(List<num> values) {
    if (values.isEmpty) return 0;
    int maxRun = 1;
    int currentRun = 1;
    for (int i = 1; i < values.length; i++) {
      if (values[i] == values[i - 1]) {
        currentRun++;
        maxRun = max(maxRun, currentRun);
      } else {
        currentRun = 1;
      }
    }
    return maxRun;
  }

  /// Detects a square-wave pattern (values alternating between 0 and X).
  static bool isSquareWave(List<num> values, {int minLength = 6}) {
    if (values.length < minLength) return false;

    // Find non-zero values
    final nonZero = values.where((v) => v != 0).toList();
    if (nonZero.isEmpty) return false;

    // Check if all non-zero values are the same
    final targetValue = nonZero.first;
    if (!nonZero.every((v) => v == targetValue)) return false;

    // Check alternating pattern
    int alternations = 0;
    for (int i = 1; i < values.length; i++) {
      if ((values[i] == 0 && values[i - 1] == targetValue) ||
          (values[i] == targetValue && values[i - 1] == 0)) {
        alternations++;
      }
    }

    // At least 80% of transitions should be alternating
    return alternations >= (values.length - 1) * 0.8;
  }

  /// Checks if values are locked to a narrow band.
  /// Returns true if all values fall within [center - bandwidth, center + bandwidth].
  static bool isNarrowBand(List<double> values,
      {double bandwidth = 2.0}) {
    if (values.isEmpty) return false;
    final avg = mean(values);
    return values.every((v) => (v - avg).abs() <= bandwidth);
  }

  /// Checks if a value is a "round number" (ending in 00 or 50).
  static bool isRoundNumber(int value) {
    return value % 50 == 0 && value > 0;
  }

  /// Calculates the distance between two GPS coordinates using Haversine formula.
  /// Returns distance in meters.
  static double haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0; // meters
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;
}
