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
