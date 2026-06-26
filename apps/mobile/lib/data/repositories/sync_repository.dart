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
          throw DioException(
            requestOptions: response.requestOptions,
            message: 'Unexpected status: ${response.statusCode}',
          );
        }
      } on DioException catch (e) {
        await _handleSyncError(item, e.message ?? 'Network error');
        failed++;
      } catch (e) {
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
