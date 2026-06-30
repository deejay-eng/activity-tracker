import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../data/datasources/health_datasource.dart';
import '../data/repositories/chunk_repository.dart';
import 'hmac_service.dart';

/// Service for building 5-minute chunks from collected data.
///
/// Aggregates health, sensor, GPS, and activity data into standardized
/// chunks. Creates both raw chunks (unmarked data) and marked chunks
/// (with fraud analysis scores).
///
/// Follows the DUAL COLLECTION pattern:
/// - raw_chunks: Immutable, append-only. NEVER modified or deleted.
/// - marked_chunks: Contains risk scores and flags.
class ChunkBuilderService {
  final _uuid = const Uuid();
  ChunkRepository? _chunkRepository;
  String _userId = 'unknown';
  String _timezone = 'UTC';

  /// Initialize with dependencies.
  void initialize({
    required ChunkRepository chunkRepository,
    required String userId,
    String timezone = 'UTC',
  }) {
    _chunkRepository = chunkRepository;
    _userId = userId;
    _timezone = timezone;
  }

  /// Build and save a chunk from collected data.
  ///
  /// Called every 5 minutes by the background service.
  Future<String> buildAndSaveChunk({
    Map<String, dynamic>? healthData,
    Map<String, dynamic>? sensorData,
    Map<String, dynamic>? gpsData,
    List<Map<String, dynamic>>? activityData,
    Map<String, dynamic>? deviceInfo,
  }) async {
    final now = DateTime.now();
    final chunkIndex = _computeChunkIndex(now);
    final chunkStart = _computeChunkStartTime(now);
    final chunkEnd = chunkStart.add(
      const Duration(minutes: AppConstants.chunkDurationMinutes),
    );
    final date = _formatDate(now);
    final chunkId = _uuid.v4();

    // Compute data sources
    final dataSources = <String>[];
    if (healthData != null &&
        (healthData['totalSteps'] as int? ?? 0) > 0) {
      dataSources.add('health_connect');
    }
    if (sensorData != null &&
        (sensorData['accelSamples'] as List?)?.isNotEmpty == true) {
      dataSources.add('accelerometer');
    }
    if (gpsData != null &&
        (gpsData['points'] as List?)?.isNotEmpty == true) {
      dataSources.add('gps');
    }
    if (sensorData != null &&
        sensorData['stepCounterValue'] != null) {
      dataSources.add('hardware_step_counter');
    }

    // Compute HMAC signature
    final payload = jsonEncode({
      'chunkId': chunkId,
      'userId': _userId,
      'date': date,
      'chunkIndex': chunkIndex,
      'healthData': healthData,
      'sensorData': sensorData,
      'gpsData': gpsData,
    });
    final hmac = HmacService.sign(payload);

    // Save raw chunk (NEVER deleted)
    if (_chunkRepository != null) {
      await _chunkRepository!.saveRawChunk(
        chunkId: chunkId,
        userId: _userId,
        date: date,
        chunkIndex: chunkIndex,
        chunkStartTime: chunkStart,
        chunkEndTime: chunkEnd,
        timezone: _timezone,
        healthData: healthData,
        sensorData: sensorData,
        gpsData: gpsData,
        activityData: activityData,
        deviceInfo: deviceInfo,
        dataSources: dataSources,
        hmacSignature: hmac,
      );
    }

    return chunkId;
  }

  /// Build an empty chunk for a time window with no data.
  Future<String> buildEmptyChunk({
    required int chunkIndex,
    required DateTime chunkStart,
    required DateTime chunkEnd,
    required String date,
  }) async {
    final chunkId = _uuid.v4();

    if (_chunkRepository != null) {
      await _chunkRepository!.saveRawChunk(
        chunkId: chunkId,
        userId: _userId,
        date: date,
        chunkIndex: chunkIndex,
        chunkStartTime: chunkStart,
        chunkEndTime: chunkEnd,
        timezone: _timezone,
        healthData: {
          'totalSteps': 0,
          'totalDistanceMeters': 0.0,
          'activeCalories': 0.0,
          'rawRecords': [],
        },
        sensorData: {
          'accelSamples': [],
          'gyroSamples': [],
          'magSamples': [],
          'pressureSamples': [],
        },
        gpsData: {'points': []},
        activityData: [],
        dataSources: [],
      );
    }

    return chunkId;
  }

  /// Fill in empty chunks for gaps in data collection.
  Future<void> fillEmptyChunks(String date) async {
    if (_chunkRepository == null) return;

    final existingCount =
        await _chunkRepository!.countRawChunksForDate(date);
    if (existingCount >= AppConstants.chunksPerDay) return;

    final existing =
        await _chunkRepository!.getRawChunksByDate(date);
    final existingIndices =
        existing.map((c) => c['chunk_index'] as int).toSet();

    final parsedDate = DateTime.parse(date);
    final dayStart =
        DateTime(parsedDate.year, parsedDate.month, parsedDate.day);

    for (int i = 0; i < AppConstants.chunksPerDay; i++) {
      if (existingIndices.contains(i)) continue;

      final chunkStart = dayStart.add(
        Duration(minutes: i * AppConstants.chunkDurationMinutes),
      );
      final chunkEnd = chunkStart.add(
        const Duration(minutes: AppConstants.chunkDurationMinutes),
      );

      // Only fill past chunks
      if (chunkStart.isAfter(DateTime.now())) break;

      await buildEmptyChunk(
        chunkIndex: i,
        chunkStart: chunkStart,
        chunkEnd: chunkEnd,
        date: date,
      );
    }
  }

  /// Compute the chunk index (0-287) for a given time.
  int _computeChunkIndex(DateTime time) {
    final minutesSinceMidnight = time.hour * 60 + time.minute;
    return minutesSinceMidnight ~/ AppConstants.chunkDurationMinutes;
  }

  /// Compute the start time of the chunk containing [time].
  DateTime _computeChunkStartTime(DateTime time) {
    final index = _computeChunkIndex(time);
    return DateTime(
      time.year,
      time.month,
      time.day,
      0,
      index * AppConstants.chunkDurationMinutes,
    );
  }

  /// Format date as YYYY-MM-DD.
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Fetch today's health data from Health Connect and save to local DB.
  ///
  /// Uses Health Connect's aggregation API for step counts (accurate,
  /// deduplicated) and raw data for other metrics.
  Future<void> fillHistoricalChunks({
    required String date,
    required HealthDatasource healthDatasource,
  }) async {
    if (_chunkRepository == null) return;

    final parsedDate = DateTime.parse(date);
    final dayStart = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
    final now = DateTime.now();
    final dayEnd = now.isBefore(dayStart.add(const Duration(days: 1)))
        ? now
        : dayStart.add(const Duration(days: 1));

    // Read all raw health data for the day in ONE batch call (for non-step metrics)
    final allHealthData = await healthDatasource.readHealthData(
      start: dayStart,
      end: dayEnd,
    );

    debugPrint('[ChunkBuilder] Read ${allHealthData.length} raw health data points for $date');
    double rawTotalDistance = 0;
    double rawTotalActiveCalories = 0;
    double rawTotalTotalCalories = 0;
    for (final point in allHealthData) {
      double val = 0;
      if (point.value is NumericHealthValue) {
        val = (point.value as NumericHealthValue).numericValue.toDouble();
      }
      if (point.type == HealthDataType.DISTANCE_DELTA) {
        rawTotalDistance += val;
      } else if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED) {
        rawTotalActiveCalories += val;
      } else if (point.type == HealthDataType.TOTAL_CALORIES_BURNED) {
        rawTotalTotalCalories += val;
      }
      debugPrint('[ChunkBuilder Debug] Raw Point: type=${point.type.name}, value=$val, unit=${point.unit.name}, range=${point.dateFrom.toLocal()} -> ${point.dateTo.toLocal()}');
    }
    debugPrint('[ChunkBuilder Debug] Raw Daily Totals: distance=$rawTotalDistance, activeCalories=$rawTotalActiveCalories, totalCalories=$rawTotalTotalCalories');

    // Get existing chunk indices so we don't overwrite
    final existing = await _chunkRepository!.getRawChunksByDate(date);
    final existingIndices = existing.map((c) => c['chunk_index'] as int).toSet();

    // Compute how many chunks have elapsed so far today
    final maxChunkIndex = now.isBefore(dayStart.add(const Duration(days: 1)))
        ? _computeChunkIndex(now)
        : AppConstants.chunksPerDay - 1;

    int savedCount = 0;

    for (int i = 0; i <= maxChunkIndex && i < AppConstants.chunksPerDay; i++) {
      if (existingIndices.contains(i)) continue;

      final chunkStart = dayStart.add(
        Duration(minutes: i * AppConstants.chunkDurationMinutes),
      );
      final chunkEnd = chunkStart.add(
        const Duration(minutes: AppConstants.chunkDurationMinutes),
      );

      // Calculate steps from allHealthData to avoid N+1 API calls and rate limiting
      int totalSteps = 0;

      // Filter raw data for non-step metrics in this chunk window
      double totalDistance = 0;
      double activeCalories = 0;
      double? floorsClimbed;
      final heartRates = <double>[];
      final rawRecords = <Map<String, dynamic>>[];

      for (final point in allHealthData) {
        if (point.dateFrom.isBefore(chunkEnd) && !point.dateTo.isBefore(chunkStart)) {
          double numericValue = 0;
          final value = point.value;
          if (value is NumericHealthValue) {
            numericValue = value.numericValue.toDouble();
          }

          // Convert unit if necessary
          if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED ||
              point.type == HealthDataType.TOTAL_CALORIES_BURNED) {
            if (point.unit.name == 'CALORIE' || point.unit.name == 'SMALL_CALORIE') {
              numericValue /= 1000.0; // convert small calories (cal) to kcal
            } else if (point.unit.name == 'JOULE') {
              numericValue *= 0.000239006; // convert J to kcal
            } else if (point.unit.name == 'KILOJOULE') {
              numericValue *= 0.239006;
            }
          } else if (point.type == HealthDataType.DISTANCE_DELTA) {
            if (point.unit == HealthDataUnit.MILE) {
              numericValue *= 1609.34; // convert miles to meters
            }
          }

          final isCumulative = point.type == HealthDataType.DISTANCE_DELTA ||
              point.type == HealthDataType.STEPS ||
              point.type == HealthDataType.ACTIVE_ENERGY_BURNED ||
              point.type == HealthDataType.TOTAL_CALORIES_BURNED ||
              point.type == HealthDataType.FLIGHTS_CLIMBED;

          double portionValue = numericValue;
          final totalDurationMs = point.dateTo.difference(point.dateFrom).inMilliseconds;
          if (isCumulative && totalDurationMs > 0) {
            final overlapStart = point.dateFrom.isAfter(chunkStart) ? point.dateFrom : chunkStart;
            final overlapEnd = point.dateTo.isBefore(chunkEnd) ? point.dateTo : chunkEnd;
            final overlapDurationMs = overlapEnd.difference(overlapStart).inMilliseconds;
            if (overlapDurationMs > 0) {
              portionValue = numericValue * (overlapDurationMs / totalDurationMs);
            } else {
              portionValue = 0.0;
            }
          }

          // Skip if cumulative and has duration but zero overlap with this chunk
          if (isCumulative && portionValue == 0.0 && totalDurationMs > 0) {
            continue;
          }

          rawRecords.add({
            'type': point.type.name,
            'value': portionValue,
            'unit': point.unit.name,
            'startTime': point.dateFrom.toIso8601String(),
            'endTime': point.dateTo.toIso8601String(),
            'sourceApp': point.sourceName,
            'sourceDevice': point.sourceDeviceId,
          });

          // Aggregate metrics
          switch (point.type) {
            case HealthDataType.STEPS:
              totalSteps += portionValue.round();
              break;
            case HealthDataType.DISTANCE_DELTA:
              totalDistance += portionValue;
              break;
            case HealthDataType.HEART_RATE:
              heartRates.add(numericValue); // Use original heart rate value, not portion
              break;
            case HealthDataType.ACTIVE_ENERGY_BURNED:
              activeCalories += portionValue;
              break;
            case HealthDataType.FLIGHTS_CLIMBED:
              floorsClimbed = (floorsClimbed ?? 0) + portionValue;
              break;
            default:
              break;
          }
        }
      }

      final healthData = {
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
        'floorsClimbed': floorsClimbed,
        'sleepDetected': false,
        'rawRecords': rawRecords,
      };

      final dataSources = <String>[];
      if (totalSteps > 0) dataSources.add('health_connect');

      final chunkId = _uuid.v4();
      final payload = jsonEncode({
        'chunkId': chunkId,
        'userId': _userId,
        'date': date,
        'chunkIndex': i,
        'healthData': healthData,
      });
      final hmac = HmacService.sign(payload);

      await _chunkRepository!.saveRawChunk(
        chunkId: chunkId,
        userId: _userId,
        date: date,
        chunkIndex: i,
        chunkStartTime: chunkStart,
        chunkEndTime: chunkEnd,
        timezone: _timezone,
        healthData: healthData,
        dataSources: dataSources,
        hmacSignature: hmac,
      );
      savedCount++;
    }

    debugPrint('[ChunkBuilder] Saved $savedCount new chunks for $date');
  }

  /// Get total steps for a date using Health Connect's aggregation API.
  /// This is the accurate, deduplicated count that matches what HC shows.
  Future<int> getTotalStepsFromHealthConnect({
    required DateTime date,
    required HealthDatasource healthDatasource,
  }) async {
    final dayStart = DateTime(date.year, date.month, date.day);
    final now = DateTime.now();
    final end = now.isBefore(dayStart.add(const Duration(days: 1)))
        ? now
        : dayStart.add(const Duration(days: 1));

    return healthDatasource.getTotalSteps(start: dayStart, end: end);
  }
}
