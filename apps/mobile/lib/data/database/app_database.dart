import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'app_database.g.dart';

// ═══════════════════════════════════════════════════════════════
// TABLE DEFINITIONS
// ═══════════════════════════════════════════════════════════════

/// Raw chunks — immutable, append-only. NEVER DELETE.
///
/// Stores data exactly as received from sensors and health APIs.
/// All data is preserved regardless of fraud risk score.
class RawChunks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get chunkId => text().unique()();
  TextColumn get userId => text()();
  TextColumn get date => text()(); // YYYY-MM-DD
  IntColumn get chunkIndex => integer()(); // 0-287
  DateTimeColumn get chunkStartTime => dateTime()();
  DateTimeColumn get chunkEndTime => dateTime()();
  TextColumn get timezone => text().withDefault(const Constant('UTC'))();
  TextColumn get healthDataJson => text().nullable()(); // JSON serialized
  TextColumn get sensorDataJson => text().nullable()(); // JSON serialized
  TextColumn get gpsDataJson => text().nullable()(); // JSON serialized
  TextColumn get activityDataJson => text().nullable()(); // JSON serialized
  TextColumn get deviceInfoJson => text().nullable()(); // JSON serialized
  TextColumn get dataSources => text().withDefault(const Constant('[]'))();
  DateTimeColumn get receivedAt =>
      dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))(); // pending/synced/failed
  TextColumn get hmacSignature => text().nullable()();
}

/// Marked chunks — risk scores and fraud flags.
///
/// References a raw chunk but contains only analysis results.
/// Raw data is NEVER deleted regardless of risk score.
class MarkedChunks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get chunkId => text().unique()(); // References RawChunks.chunkId
  TextColumn get userId => text()();
  TextColumn get date => text()();
  IntColumn get chunkIndex => integer()();
  DateTimeColumn get chunkStartTime => dateTime()();
  DateTimeColumn get chunkEndTime => dateTime()();
  TextColumn get timezone => text().withDefault(const Constant('UTC'))();
  IntColumn get compositeScore => integer().withDefault(const Constant(0))();
  TextColumn get riskLabel =>
      text().withDefault(const Constant('green'))(); // green/yellow/orange/red
  IntColumn get tier1Score => integer().withDefault(const Constant(0))();
  IntColumn get tier2Score => integer().withDefault(const Constant(0))();
  IntColumn get tier3Score => integer().withDefault(const Constant(0))();
  IntColumn get tier4Score => integer().withDefault(const Constant(0))();
  IntColumn get tier5Score => integer().withDefault(const Constant(0))();
  TextColumn get flagsJson => text().withDefault(const Constant('{}'))();
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending'))();
  BoolColumn get rawDataRetained =>
      boolean().withDefault(const Constant(true))(); // Always true
}

/// Sync queue — tracks pending uploads.
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get chunkId => text()();
  TextColumn get chunkType => text()(); // 'raw' or 'marked'
  TextColumn get payloadJson => text()();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get errorMessage => text().nullable()();
  TextColumn get hmacSignature => text().nullable()();
}

// ═══════════════════════════════════════════════════════════════
// DATABASE DEFINITION
// ═══════════════════════════════════════════════════════════════

@DriftDatabase(tables: [RawChunks, MarkedChunks, SyncQueue])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Future migrations go here
      },
    );
  }

  // ── Raw Chunks DAO ──────────────────────────────────────────

  /// Insert a raw chunk. NEVER provides a delete method.
  Future<int> insertRawChunk(RawChunksCompanion chunk) {
    return into(rawChunks).insert(chunk,
        mode: InsertMode.insertOrReplace);
  }

  /// Get raw chunks for a specific date.
  Future<List<Map<String, dynamic>>> getRawChunksByDate(String date) async {
    final query = select(rawChunks)
      ..where((t) => t.date.equals(date))
      ..orderBy([(t) => OrderingTerm.asc(t.chunkIndex)]);
    final rows = await query.get();
    return rows.map((row) => {
      'id': row.id,
      'chunk_id': row.chunkId,
      'user_id': row.userId,
      'date': row.date,
      'chunk_index': row.chunkIndex,
      'chunk_start_time': row.chunkStartTime.toIso8601String(),
      'chunk_end_time': row.chunkEndTime.toIso8601String(),
      'timezone': row.timezone,
      'health_data_json': row.healthDataJson != null
          ? jsonDecode(row.healthDataJson!)
          : null,
      'sensor_data_json': row.sensorDataJson != null
          ? jsonDecode(row.sensorDataJson!)
          : null,
      'gps_data_json':
          row.gpsDataJson != null ? jsonDecode(row.gpsDataJson!) : null,
      'activity_data_json': row.activityDataJson != null
          ? jsonDecode(row.activityDataJson!)
          : null,
      'device_info_json': row.deviceInfoJson != null
          ? jsonDecode(row.deviceInfoJson!)
          : null,
      'data_sources': jsonDecode(row.dataSources),
      'received_at': row.receivedAt.toIso8601String(),
      'sync_status': row.syncStatus,
      'hmac_signature': row.hmacSignature,
    }).toList();
  }

  /// Get a single raw chunk by chunkId.
  Future<RawChunk?> getRawChunkById(String chunkId) async {
    final query = select(rawChunks)
      ..where((t) => t.chunkId.equals(chunkId));
    return query.getSingleOrNull();
  }

  /// Update sync status for a raw chunk. NEVER deletes.
  Future<void> updateRawChunkSyncStatus(
      String chunkId, String status) async {
    await (update(rawChunks)..where((t) => t.chunkId.equals(chunkId)))
        .write(RawChunksCompanion(syncStatus: Value(status)));
  }

  /// Get all unsynchronized raw chunks.
  Future<List<RawChunk>> getUnsyncedRawChunks() async {
    final query = select(rawChunks)
      ..where((t) => t.syncStatus.equals('pending'));
    return query.get();
  }

  /// Count raw chunks for a date.
  Future<int> countRawChunksForDate(String date) async {
    final query = selectOnly(rawChunks)
      ..addColumns([rawChunks.id.count()])
      ..where(rawChunks.date.equals(date));
    final result = await query.getSingle();
    return result.read(rawChunks.id.count()) ?? 0;
  }

  /// Clear raw chunks for a specific date (used for re-sync with corrected data).
  Future<int> clearRawChunksForDate(String date) {
    return (delete(rawChunks)..where((t) => t.date.equals(date))).go();
  }

  // ── Marked Chunks DAO ──────────────────────────────────────

  /// Insert a marked chunk.
  Future<int> insertMarkedChunk(MarkedChunksCompanion chunk) {
    return into(markedChunks).insert(chunk,
        mode: InsertMode.insertOrReplace);
  }

  /// Get marked chunks for a date.
  Future<List<Map<String, dynamic>>> getMarkedChunksByDate(
      String date) async {
    final query = select(markedChunks)
      ..where((t) => t.date.equals(date))
      ..orderBy([(t) => OrderingTerm.asc(t.chunkIndex)]);
    final rows = await query.get();
    return rows.map((row) => {
      'id': row.id,
      'chunk_id': row.chunkId,
      'user_id': row.userId,
      'date': row.date,
      'chunk_index': row.chunkIndex,
      'chunk_start_time': row.chunkStartTime.toIso8601String(),
      'chunk_end_time': row.chunkEndTime.toIso8601String(),
      'timezone': row.timezone,
      'composite_score': row.compositeScore,
      'risk_label': row.riskLabel,
      'tier1_score': row.tier1Score,
      'tier2_score': row.tier2Score,
      'tier3_score': row.tier3Score,
      'tier4_score': row.tier4Score,
      'tier5_score': row.tier5Score,
      'flags_json': jsonDecode(row.flagsJson),
      'sync_status': row.syncStatus,
      'raw_data_retained': row.rawDataRetained,
    }).toList();
  }

  /// Get marked chunk by ID.
  Future<MarkedChunk?> getMarkedChunkById(String chunkId) async {
    final query = select(markedChunks)
      ..where((t) => t.chunkId.equals(chunkId));
    return query.getSingleOrNull();
  }

  /// Get all flagged (non-green) chunks.
  Future<List<MarkedChunk>> getFlaggedChunks({int limit = 100}) async {
    final query = select(markedChunks)
      ..where((t) => t.riskLabel.isNotIn(['green']))
      ..orderBy([(t) => OrderingTerm.desc(t.chunkStartTime)])
      ..limit(limit);
    return query.get();
  }

  /// Get risk distribution for a date.
  Future<Map<String, int>> getRiskDistribution(String date) async {
    final chunks = await getMarkedChunksByDate(date);
    final dist = <String, int>{
      'green': 0,
      'yellow': 0,
      'orange': 0,
      'red': 0,
    };
    for (final c in chunks) {
      final label = c['risk_label'] as String;
      dist[label] = (dist[label] ?? 0) + 1;
    }
    return dist;
  }

  // ── Sync Queue DAO ─────────────────────────────────────────

  /// Add item to sync queue.
  Future<int> addToSyncQueue(SyncQueueCompanion item) {
    return into(syncQueue).insert(item);
  }

  /// Get pending sync items.
  Future<List<SyncQueueData>> getPendingSyncItems({int limit = 50}) async {
    final query = select(syncQueue)
      ..where((t) => t.status.equals('pending'))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
      ..limit(limit);
    return query.get();
  }

  /// Update sync queue item status.
  Future<void> updateSyncQueueStatus(
    int id, {
    required String status,
    String? errorMessage,
  }) async {
    await (update(syncQueue)..where((t) => t.id.equals(id))).write(
      SyncQueueCompanion(
        status: Value(status),
        lastAttemptAt: Value(DateTime.now()),
        retryCount: const Value.absent(), // Handled separately
        errorMessage: Value(errorMessage),
      ),
    );
  }

  /// Increment retry count.
  Future<void> incrementRetryCount(int id) async {
    await customStatement(
        'UPDATE sync_queue SET retry_count = retry_count + 1 WHERE id = ?',
        [id]);
  }

  /// Remove synced items from queue.
  Future<int> removeSyncedItems() {
    return (delete(syncQueue)..where((t) => t.status.equals('synced'))).go();
  }

  /// Count pending items.
  Future<int> countPendingItems() async {
    final query = selectOnly(syncQueue)
      ..addColumns([syncQueue.id.count()])
      ..where(syncQueue.status.equals('pending'));
    final result = await query.getSingle();
    return result.read(syncQueue.id.count()) ?? 0;
  }
}

// ═══════════════════════════════════════════════════════════════
// DATABASE CONNECTION
// ═══════════════════════════════════════════════════════════════

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'fake_step_detector.sqlite'));
    return NativeDatabase.createInBackground(file, logStatements: false);
  });
}
