import 'dart:convert';
import 'package:drift/drift.dart';
import '../database/app_database.dart';

/// Repository for managing raw and marked chunks.
///
/// CRITICAL: This repository NEVER deletes raw chunks.
/// All step data is preserved regardless of fraud risk score.
class ChunkRepository {
  final AppDatabase database;

  const ChunkRepository({required this.database});

  // ── Raw Chunks ──────────────────────────────────────────────

  /// Save a raw chunk to local storage. NEVER deletes.
  Future<void> saveRawChunk({
    required String chunkId,
    required String userId,
    required String date,
    required int chunkIndex,
    required DateTime chunkStartTime,
    required DateTime chunkEndTime,
    required String timezone,
    Map<String, dynamic>? healthData,
    Map<String, dynamic>? sensorData,
    Map<String, dynamic>? gpsData,
    List<Map<String, dynamic>>? activityData,
    Map<String, dynamic>? deviceInfo,
    List<String>? dataSources,
    String? hmacSignature,
  }) async {
    await database.insertRawChunk(RawChunksCompanion(
      chunkId: Value(chunkId),
      userId: Value(userId),
      date: Value(date),
      chunkIndex: Value(chunkIndex),
      chunkStartTime: Value(chunkStartTime),
      chunkEndTime: Value(chunkEndTime),
      timezone: Value(timezone),
      healthDataJson:
          Value(healthData != null ? jsonEncode(healthData) : null),
      sensorDataJson:
          Value(sensorData != null ? jsonEncode(sensorData) : null),
      gpsDataJson: Value(gpsData != null ? jsonEncode(gpsData) : null),
      activityDataJson:
          Value(activityData != null ? jsonEncode(activityData) : null),
      deviceInfoJson:
          Value(deviceInfo != null ? jsonEncode(deviceInfo) : null),
      dataSources:
          Value(dataSources != null ? jsonEncode(dataSources) : '[]'),
      receivedAt: Value(DateTime.now()),
      syncStatus: const Value('pending'),
      hmacSignature: Value(hmacSignature),
    ));

    // Construct the payload for backend upload in the format it expects
    final payload = {
      'user_id': userId,
      'date': date,
      'chunk_index': chunkIndex,
      'start_time': chunkStartTime.toUtc().toIso8601String(),
      'end_time': chunkEndTime.toUtc().toIso8601String(),
      'health_data': {
        'steps': healthData?['totalSteps'] ?? 0,
        'distance_meters': (healthData?['totalDistanceMeters'] as num?)?.toDouble() ?? 0.0,
        'calories': (healthData?['activeCalories'] as num?)?.toDouble() ?? 0.0,
        'floors_climbed': (healthData?['floorsClimbed'] as num?)?.toInt() ?? 0,
        'active_minutes': (healthData?['activeMinutes'] as num?)?.toDouble() ?? 0.0,
      },
      'sensor_data': {
        'sampling_rate_hz': 50.0,
        'summary_rate_hz': 1.0,
        
        // Aggregated statistical summaries
        if (sensorData?['accel_stats'] != null) 'accel_stats': sensorData?['accel_stats'],
        if (sensorData?['gyro_stats'] != null) 'gyro_stats': sensorData?['gyro_stats'],
        if (sensorData?['mag_stats'] != null) 'mag_stats': sensorData?['mag_stats'],
        if (sensorData?['baro_stats'] != null) 'baro_stats': sensorData?['baro_stats'],

        // 1-second windowed timeseries
        if (sensorData?['accel_timeseries'] != null) 'accel_timeseries': sensorData?['accel_timeseries'],
        if (sensorData?['gyro_timeseries'] != null) 'gyro_timeseries': sensorData?['gyro_timeseries'],
        if (sensorData?['mag_timeseries'] != null) 'mag_timeseries': sensorData?['mag_timeseries'],
        if (sensorData?['baro_timeseries'] != null) 'baro_timeseries': sensorData?['baro_timeseries'],
      },
      'gps_data': {
        'points': (gpsData?['points'] as List?)
                ?.map((p) => {
                      'latitude': (p['latitude'] as num?)?.toDouble() ?? 0.0,
                      'longitude': (p['longitude'] as num?)?.toDouble() ?? 0.0,
                      'altitude': (p['altitude'] as num?)?.toDouble() ?? 0.0,
                      'accuracy': (p['accuracy'] as num?)?.toDouble() ?? 0.0,
                      'timestamp': p['timestamp'] ?? DateTime.now().toIso8601String(),
                    })
                .toList() ??
            [],
        'total_distance_meters': (gpsData?['totalDistanceMeters'] as num?)?.toDouble() ?? 0.0,
        'average_speed_mps': (gpsData?['avgSpeed'] as num?)?.toDouble() ?? 0.0,
      },
      'activity_data': {
        'detected_activity': activityData?.isNotEmpty == true
            ? activityData!.first['detected_activity'] ?? 'unknown'
            : 'unknown',
        'confidence': activityData?.isNotEmpty == true
            ? (activityData!.first['confidence'] as num?)?.toDouble() ?? 0.0
            : 0.0,
        'is_stationary': activityData?.isNotEmpty == true
            ? activityData!.first['is_stationary'] ?? false
            : false,
      },
      'device_info': {
        'battery_level': (deviceInfo?['battery_level'] as num?)?.toDouble() ?? 100.0,
        'is_charging': deviceInfo?['is_charging'] ?? false,
        'screen_on': deviceInfo?['screen_on'] ?? true,
        'app_in_foreground': deviceInfo?['app_in_foreground'] ?? true,
      },
      'data_sources': {
        'health_api': dataSources?.contains('health_connect') ?? false,
        'accelerometer': dataSources?.contains('accelerometer') ?? false,
        'gyroscope': dataSources?.contains('gyroscope') ?? false,
        'gps': dataSources?.contains('gps') ?? false,
        'activity_recognition': dataSources?.contains('activity_recognition') ?? false,
      },
      'client_version': '1.0.0',
    };

    final payloadJson = jsonEncode({
      'chunks': [payload],
    });

    await database.addToSyncQueue(SyncQueueCompanion(
      chunkId: Value(chunkId),
      chunkType: const Value('raw'),
      payloadJson: Value(payloadJson),
      status: const Value('pending'),
      retryCount: const Value(0),
      createdAt: Value(DateTime.now()),
      hmacSignature: Value(hmacSignature),
    ));
  }

  /// Get raw chunks for a specific date.
  Future<List<Map<String, dynamic>>> getRawChunksByDate(String date) async {
    return database.getRawChunksByDate(date);
  }

  /// Get raw chunk by ID.
  Future<RawChunk?> getRawChunkById(String chunkId) async {
    return database.getRawChunkById(chunkId);
  }

  /// Count raw chunks for a date.
  Future<int> countRawChunksForDate(String date) async {
    return database.countRawChunksForDate(date);
  }

  /// Clear raw chunks for a specific date (for re-sync).
  Future<int> clearRawChunksForDate(String date) async {
    return database.clearRawChunksForDate(date);
  }

  /// Get unsynced raw chunks.
  Future<List<RawChunk>> getUnsyncedRawChunks() async {
    return database.getUnsyncedRawChunks();
  }

  /// Update raw chunk sync status.
  Future<void> updateRawChunkSyncStatus(
      String chunkId, String status) async {
    await database.updateRawChunkSyncStatus(chunkId, status);
  }

  // ── Marked Chunks ──────────────────────────────────────────

  /// Save a marked chunk (risk analysis result).
  Future<void> saveMarkedChunk({
    required String chunkId,
    required String userId,
    required String date,
    required int chunkIndex,
    required DateTime chunkStartTime,
    required DateTime chunkEndTime,
    required String timezone,
    required int compositeScore,
    required String riskLabel,
    required int tier1Score,
    required int tier2Score,
    required int tier3Score,
    required int tier4Score,
    required int tier5Score,
    required Map<String, dynamic> flags,
  }) async {
    await database.insertMarkedChunk(MarkedChunksCompanion(
      chunkId: Value(chunkId),
      userId: Value(userId),
      date: Value(date),
      chunkIndex: Value(chunkIndex),
      chunkStartTime: Value(chunkStartTime),
      chunkEndTime: Value(chunkEndTime),
      timezone: Value(timezone),
      compositeScore: Value(compositeScore),
      riskLabel: Value(riskLabel),
      tier1Score: Value(tier1Score),
      tier2Score: Value(tier2Score),
      tier3Score: Value(tier3Score),
      tier4Score: Value(tier4Score),
      tier5Score: Value(tier5Score),
      flagsJson: Value(jsonEncode(flags)),
      syncStatus: const Value('pending'),
      rawDataRetained: const Value(true), // ALWAYS true
    ));
  }

  /// Get marked chunks for a specific date.
  Future<List<Map<String, dynamic>>> getMarkedChunksByDate(
      String date) async {
    return database.getMarkedChunksByDate(date);
  }

  /// Get marked chunk by ID.
  Future<MarkedChunk?> getMarkedChunkById(String chunkId) async {
    return database.getMarkedChunkById(chunkId);
  }

  /// Get all flagged (non-green) chunks.
  Future<List<MarkedChunk>> getFlaggedChunks({int limit = 100}) async {
    return database.getFlaggedChunks(limit: limit);
  }

  /// Get risk distribution for a date.
  Future<Map<String, int>> getRiskDistribution(String date) async {
    return database.getRiskDistribution(date);
  }

  // ── Combined ────────────────────────────────────────────────

  /// Get a combined view of raw + marked data for a specific chunk.
  Future<Map<String, dynamic>?> getChunkDetail(String chunkId) async {
    final raw = await database.getRawChunkById(chunkId);
    final marked = await database.getMarkedChunkById(chunkId);

    if (raw == null) return null;

    return {
      'raw': {
        'chunk_id': raw.chunkId,
        'user_id': raw.userId,
        'date': raw.date,
        'chunk_index': raw.chunkIndex,
        'chunk_start_time': raw.chunkStartTime.toIso8601String(),
        'chunk_end_time': raw.chunkEndTime.toIso8601String(),
        'timezone': raw.timezone,
        'health_data': raw.healthDataJson != null
            ? jsonDecode(raw.healthDataJson!)
            : null,
        'sensor_data': raw.sensorDataJson != null
            ? jsonDecode(raw.sensorDataJson!)
            : null,
        'gps_data':
            raw.gpsDataJson != null ? jsonDecode(raw.gpsDataJson!) : null,
        'activity_data': raw.activityDataJson != null
            ? jsonDecode(raw.activityDataJson!)
            : null,
        'device_info': raw.deviceInfoJson != null
            ? jsonDecode(raw.deviceInfoJson!)
            : null,
        'data_sources': jsonDecode(raw.dataSources),
        'sync_status': raw.syncStatus,
      },
      'marked': marked != null
          ? {
              'composite_score': marked.compositeScore,
              'risk_label': marked.riskLabel,
              'tier1_score': marked.tier1Score,
              'tier2_score': marked.tier2Score,
              'tier3_score': marked.tier3Score,
              'tier4_score': marked.tier4Score,
              'tier5_score': marked.tier5Score,
              'flags': jsonDecode(marked.flagsJson),
              'raw_data_retained': marked.rawDataRetained,
            }
          : null,
    };
  }
}
