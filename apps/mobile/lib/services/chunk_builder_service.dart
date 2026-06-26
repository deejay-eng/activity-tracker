import 'dart:convert';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../data/database/app_database.dart';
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
  AppDatabase? _database;
  String _userId = 'unknown';
  String _timezone = 'UTC';

  /// Initialize with dependencies.
  void initialize({
    required ChunkRepository chunkRepository,
    required AppDatabase database,
    required String userId,
    String timezone = 'UTC',
  }) {
    _chunkRepository = chunkRepository;
    _database = database;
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
}
