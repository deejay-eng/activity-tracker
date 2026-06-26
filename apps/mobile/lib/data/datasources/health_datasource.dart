import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import '../../../core/constants/app_constants.dart';

/// Wrapper around the health package for reading Health Connect / HealthKit data.
///
/// Reads steps, distance, heart rate, calories, and floors climbed
/// and organizes them into 5-minute chunks.
///
/// IMPORTANT: Uses Health Connect's aggregation API (getTotalStepsInInterval)
/// for accurate step counts. Raw getHealthDataFromTypes returns overlapping
/// records from multiple sources which causes incorrect totals.
class HealthDatasource {
  final Health _health = Health();
  bool _isAuthorized = false;
  bool _configured = false;

  /// Health data types we read.
  static const List<HealthDataType> _readTypes = [
    HealthDataType.STEPS,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.HEART_RATE,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.TOTAL_CALORIES_BURNED,
    HealthDataType.FLIGHTS_CLIMBED,
  ];

  /// Ensure Health is configured before any API call.
  Future<void> _ensureConfigured() async {
    if (!_configured) {
      await _health.configure();
      _configured = true;
    }
  }

  /// Check if Health Connect is available on this device.
  Future<bool> isHealthConnectAvailable() async {
    try {
      return await _health.isHealthConnectAvailable();
    } catch (_) {
      return false;
    }
  }

  /// Open Play Store to install Health Connect.
  Future<void> installHealthConnect() async {
    try {
      await _health.installHealthConnect();
    } catch (_) {}
  }

  /// Request health permissions.
  Future<bool> requestPermissions() async {
    try {
      await _ensureConfigured();

      if (!(await isHealthConnectAvailable())) {
        return false;
      }

      final permissions =
          _readTypes.map((_) => HealthDataAccess.READ).toList();
      _isAuthorized = await _health.requestAuthorization(
        _readTypes,
        permissions: permissions,
      );
      return _isAuthorized;
    } catch (e) {
      debugPrint('[HealthDS] Error requesting permissions: $e');
      _isAuthorized = false;
      return false;
    }
  }

  /// Check if health permissions are granted (silent, no UI).
  Future<bool> hasPermissions() async {
    if (_isAuthorized) return true;
    try {
      await _ensureConfigured();

      if (!(await isHealthConnectAvailable())) {
        return false;
      }

      final result = await _health.hasPermissions(_readTypes);
      _isAuthorized = result ?? false;
      return _isAuthorized;
    } catch (_) {
      return false;
    }
  }

  /// Ensure we're authorized before data reads.
  Future<void> _ensureAuthorized() async {
    await _ensureConfigured();
    if (!_isAuthorized) {
      final hasPerms = await _health.hasPermissions(_readTypes);
      _isAuthorized = hasPerms ?? false;
      if (!_isAuthorized) {
        await requestPermissions();
      }
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // AGGREGATED DATA (accurate, deduplicated by Health Connect)
  // ═══════════════════════════════════════════════════════════════

  /// Get the total step count for a time range using Health Connect's
  /// built-in aggregation. This is the ONLY reliable way to get step
  /// counts because it deduplicates across multiple sources (Google Fit,
  /// Samsung Health, phone pedometer, etc.) at the platform level.
  Future<int> getTotalSteps({
    required DateTime start,
    required DateTime end,
  }) async {
    await _ensureAuthorized();
    try {
      final steps = await _health.getTotalStepsInInterval(start, end);
      debugPrint('[HealthDS] Aggregated steps ($start → $end): $steps');
      return steps ?? 0;
    } catch (e) {
      debugPrint('[HealthDS] Error getting total steps: $e');
      return 0;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // RAW DATA (for detailed chunk records — non-step types only)
  // ═══════════════════════════════════════════════════════════════

  /// Read raw health data for a specific time range.
  /// Note: For STEPS, use getTotalSteps() instead for accuracy.
  Future<List<HealthDataPoint>> readHealthData({
    required DateTime start,
    required DateTime end,
  }) async {
    await _ensureAuthorized();

    try {
      final data = await _health.getHealthDataFromTypes(
        types: _readTypes,
        startTime: start,
        endTime: end,
      );

      // Use the health package's built-in deduplication
      final unique = _health.removeDuplicates(data);
      debugPrint('[HealthDS] Raw data points: ${data.length} → deduplicated: ${unique.length}');
      return unique;
    } catch (e) {
      debugPrint('[HealthDS] Error reading health data: $e');
      return [];
    }
  }

  /// Read health data for a specific 5-minute chunk.
  /// Uses aggregated step count + raw data for other metrics.
  Future<Map<String, dynamic>> readChunkHealthData({
    required DateTime chunkStart,
    required DateTime chunkEnd,
  }) async {
    // Get accurate step count via aggregation API
    final totalSteps = await getTotalSteps(start: chunkStart, end: chunkEnd);

    // Get raw data for non-step metrics
    final data = await readHealthData(start: chunkStart, end: chunkEnd);

    double totalDistance = 0;
    double activeCalories = 0;
    double totalCalories = 0;
    double? floorsClimbed;
    final heartRates = <double>[];
    final rawRecords = <Map<String, dynamic>>[];

    for (final point in data) {
      final value = point.value;
      double numericValue = 0;
      if (value is NumericHealthValue) {
        numericValue = value.numericValue.toDouble();
      }

      // Build raw record
      rawRecords.add({
        'type': point.type.name,
        'value': numericValue,
        'unit': point.unit.name,
        'startTime': point.dateFrom.toIso8601String(),
        'endTime': point.dateTo.toIso8601String(),
        'sourceApp': point.sourceName,
        'sourceDevice': point.sourceDeviceId,
      });

      // Only aggregate non-step types from raw data
      switch (point.type) {
        case HealthDataType.DISTANCE_DELTA:
          totalDistance += numericValue;
          break;
        case HealthDataType.HEART_RATE:
          heartRates.add(numericValue);
          break;
        case HealthDataType.ACTIVE_ENERGY_BURNED:
          activeCalories += numericValue;
          break;
        case HealthDataType.TOTAL_CALORIES_BURNED:
          totalCalories += numericValue;
          break;
        case HealthDataType.FLIGHTS_CLIMBED:
          floorsClimbed = (floorsClimbed ?? 0) + numericValue;
          break;
        default:
          break;
      }
    }

    return {
      'totalSteps': totalSteps,
      'totalDistanceMeters': totalDistance,
      'avgHeartRate': heartRates.isNotEmpty
          ? heartRates.reduce((a, b) => a + b) / heartRates.length
          : null,
      'maxHeartRate': heartRates.isNotEmpty
          ? heartRates.reduce((a, b) => a > b ? a : b)
          : null,
      'minHeartRate': heartRates.isNotEmpty
          ? heartRates.reduce((a, b) => a < b ? a : b)
          : null,
      'activeCalories': activeCalories,
      'totalCalories': totalCalories,
      'floorsClimbed': floorsClimbed,
      'sleepDetected': false,
      'rawRecords': rawRecords,
    };
  }

  /// Read health data for an entire day, split into 5-minute chunks.
  Future<List<Map<String, dynamic>>> readDayChunks(DateTime date) async {
    final dayStart = DateTime(date.year, date.month, date.day);
    final chunks = <Map<String, dynamic>>[];

    for (int i = 0; i < AppConstants.chunksPerDay; i++) {
      final chunkStart = dayStart.add(
        Duration(minutes: i * AppConstants.chunkDurationMinutes),
      );
      final chunkEnd = chunkStart.add(
        const Duration(minutes: AppConstants.chunkDurationMinutes),
      );

      // Only read past chunks
      if (chunkStart.isAfter(DateTime.now())) break;

      final chunkData = await readChunkHealthData(
        chunkStart: chunkStart,
        chunkEnd: chunkEnd,
      );

      chunks.add({
        'chunkIndex': i,
        'chunkStartTime': chunkStart.toIso8601String(),
        'chunkEndTime': chunkEnd.toIso8601String(),
        ...chunkData,
      });
    }

    return chunks;
  }

  /// Get data sources that contributed to health data.
  Future<Set<String>> getDataSources({
    required DateTime start,
    required DateTime end,
  }) async {
    final data = await readHealthData(start: start, end: end);
    return data.map((p) => p.sourceName).whereType<String>().toSet();
  }
}
