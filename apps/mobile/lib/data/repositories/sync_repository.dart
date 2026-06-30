import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';

/// Repository for managing the upload sync queue.
///
/// Queues chunks for upload, handles retries with exponential backoff,
/// and tracks sync status. Chunks are NEVER deleted from the local database.
class SyncRepository {
  final AppDatabase database;
  final Dio dio;

  const SyncRepository({required this.database, required this.dio});

  /// Queue a chunk for upload.
  Future<void> queueForUpload({
    required String chunkId,
    required String chunkType,
    required String payloadJson,
    String? hmacSignature,
  }) async {
    await database.addToSyncQueue(SyncQueueCompanion(
      chunkId: Value(chunkId),
      chunkType: Value(chunkType),
      payloadJson: Value(payloadJson),
      status: const Value('pending'),
      retryCount: const Value(0),
      createdAt: Value(DateTime.now()),
      hmacSignature: Value(hmacSignature),
    ));
  }

  /// Process pending sync queue items.
  ///
  /// Uploads chunks to the backend with retry logic.
  Future<SyncResult> processSyncQueue({int batchSize = 10}) async {
    final pendingItems =
        await database.getPendingSyncItems(limit: batchSize);

    if (pendingItems.isEmpty) {
      return SyncResult(uploaded: 0, failed: 0, remaining: 0);
    }

    int uploaded = 0;
    int failed = 0;

    for (final item in pendingItems) {
      try {
        // Mark as in progress
        await database.updateSyncQueueStatus(
          item.id,
          status: 'in_progress',
        );

        // Determine endpoint
        final endpoint = item.chunkType == 'raw'
            ? ApiEndpoints.uploadRawChunks
            : ApiEndpoints.uploadMarkedChunks;
        print("nikhil 222");
        // Upload
        final response = await dio.post(
          endpoint,
          data: jsonDecode(item.payloadJson),
          options: Options(
            headers: {
              if (item.hmacSignature != null)
                'X-HMAC-Signature': item.hmacSignature,
            },
          ),
        );

        print("nikhil 555 ${response.statusCode}");

        if (response.statusCode == 200 || response.statusCode == 201) {
          // Mark as synced
          await database.updateSyncQueueStatus(
            item.id,
            status: 'synced',
          );

          // Update chunk sync status
          if (item.chunkType == 'raw') {
            await database.updateRawChunkSyncStatus(
                item.chunkId, 'synced');
          }

          uploaded++;
        } else {
          print('nikhil Unexpected status: ${response.statusCode}');
          throw DioException(
            requestOptions: response.requestOptions,
            message: 'Unexpected status: ${response.statusCode}',
          );
        }
      } on DioException catch (e) {
        print('nikhil 3333 ${e}');
        await _handleSyncError(item, e.message ?? 'Network error');
        failed++;
      } catch (e) {
        print('nikhil 444 ${e}');
        await _handleSyncError(item, e.toString());
        failed++;
      }
    }

    // Clean up synced items
    await database.removeSyncedItems();

    final remaining = await database.countPendingItems();

    return SyncResult(
      uploaded: uploaded,
      failed: failed,
      remaining: remaining,
    );
  }

  /// Handle a sync error with exponential backoff.
  Future<void> _handleSyncError(
      SyncQueueData item, String errorMessage) async {
    final newRetryCount = item.retryCount + 1;

    if (newRetryCount >= AppConstants.maxSyncRetryAttempts) {
      // Max retries reached — mark as failed
      await database.updateSyncQueueStatus(
        item.id,
        status: 'failed',
        errorMessage: 'Max retries exceeded: $errorMessage',
      );
    } else {
      // Mark as pending for retry
      await database.updateSyncQueueStatus(
        item.id,
        status: 'pending',
        errorMessage: errorMessage,
      );
      await database.incrementRetryCount(item.id);
    }
  }

  /// Get sync status summary.
  Future<Map<String, int>> getSyncStatus() async {
    final pending = await database.countPendingItems();
    return {
      'pending': pending,
    };
  }

  /// Retry all failed items.
  Future<void> retryFailedItems() async {
    await database.customStatement(
        "UPDATE sync_queue SET status = 'pending', retry_count = 0 WHERE status = 'failed'");
  }

  /// Fetch marked chunks for a date from the backend and save them locally.
  Future<void> fetchAndSaveMarkedChunks(String userId, String date) async {
    try {
      final response = await dio.get(
        '${ApiEndpoints.apiPrefix}/chunks/marked/$userId',
        queryParameters: {'date': date},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final chunks = data['chunks'] as List?;
        if (chunks != null) {
          for (final c in chunks) {
            final chunkId = c['chunk_id'] as String;
            final chunkIndex = c['chunk_index'] as int;
            final chunkStartTime = DateTime.parse(c['start_time']);
            final chunkEndTime = DateTime.parse(c['end_time']);
            final timezone = c['timezone'] as String? ?? 'UTC';
            
            final riskScores = c['risk_scores'] as Map<String, dynamic>? ?? {};
            final compositeScoreFloat = (c['composite_score'] as num?)?.toDouble() ?? 0.0;
            final compositeScore = (compositeScoreFloat * 100).round();
            
            final serverLabel = c['risk_label'] as String? ?? 'clean';
            final riskLabel = _mapRiskLabel(serverLabel);
            
            final t1 = (riskScores['tier1_physical']?['score'] as num?)?.toDouble() ?? 0.0;
            final t2 = (riskScores['tier2_machine']?['score'] as num?)?.toDouble() ?? 0.0;
            final t3 = (riskScores['tier3_temporal']?['score'] as num?)?.toDouble() ?? 0.0;
            final t4 = (riskScores['tier4_cross_modal']?['score'] as num?)?.toDouble() ?? 0.0;
            final t5 = (riskScores['tier5_spectral']?['score'] as num?)?.toDouble() ?? 0.0;
            
            final flags = (riskScores['all_flags'] as List?)?.cast<String>() ?? <String>[];
            
            // Insert or update in marked_chunks table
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
              tier1Score: Value((t1 * 100).round()),
              tier2Score: Value((t2 * 100).round()),
              tier3Score: Value((t3 * 100).round()),
              tier4Score: Value((t4 * 100).round()),
              tier5Score: Value((t5 * 100).round()),
              flagsJson: Value(jsonEncode(flags)),
              syncStatus: const Value('synced'),
              rawDataRetained: const Value(true),
            ));
          }
        }
      }
    } catch (e) {
      // Log or ignore
    }
  }

  String _mapRiskLabel(String serverLabel) {
    switch (serverLabel) {
      case 'clean':
        return 'green';
      case 'low':
        return 'yellow';
      case 'medium':
        return 'orange';
      case 'high':
      case 'critical':
        return 'red';
      default:
        return 'green';
    }
  }
}

/// Result of a sync operation.
class SyncResult {
  final int uploaded;
  final int failed;
  final int remaining;

  const SyncResult({
    required this.uploaded,
    required this.failed,
    required this.remaining,
  });

  bool get hasErrors => failed > 0;
  bool get isComplete => remaining == 0;
}
