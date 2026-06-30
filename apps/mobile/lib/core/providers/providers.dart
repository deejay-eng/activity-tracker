import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../../data/database/app_database.dart';
import '../../data/datasources/health_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/chunk_repository.dart';
import '../../data/repositories/sync_repository.dart';
import '../../services/chunk_builder_service.dart';
import '../../services/dio_client.dart';

// ── SharedPreferences ─────────────────────────────────────────
/// Must be overridden in ProviderScope at app start.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

// ── Onboarding State ──────────────────────────────────────────
final isOnboardedProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(AppConstants.keyOnboardingComplete) ?? false;
});

final completeOnboardingProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(AppConstants.keyOnboardingComplete, true);
  };
});

// ── Dio HTTP Client ───────────────────────────────────────────
final dioProvider = Provider<Dio>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return DioClient.create(prefs);
});

// ── Database ──────────────────────────────────────────────────
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

// ── Auth Repository ───────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthRepository(dio: dio, prefs: prefs);
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getString(AppConstants.keyAccessToken) != null;
});

final userIdProvider = Provider<String?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getString(AppConstants.keyUserId);
});

// ── Chunk Repository ──────────────────────────────────────────
final chunkRepositoryProvider = Provider<ChunkRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ChunkRepository(database: db);
});

// ── Sync Repository ──────────────────────────────────────────
final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final dio = ref.watch(dioProvider);
  return SyncRepository(database: db, dio: dio);
});

// ── Sync Status ──────────────────────────────────────────────
final lastSyncTimeProvider = Provider<DateTime?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final timestamp = prefs.getString(AppConstants.keyLastSyncTime);
  if (timestamp == null) return null;
  return DateTime.tryParse(timestamp);
});

// ── Settings ──────────────────────────────────────────────────
final syncIntervalProvider = Provider<int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getInt(AppConstants.keySyncInterval) ??
      AppConstants.defaultSyncIntervalMinutes;
});

final notificationsEnabledProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(AppConstants.keyNotificationsEnabled) ?? true;
});

final fraudAlertsEnabledProvider = Provider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool(AppConstants.keyFraudAlertsEnabled) ?? true;
});

// ── Health Datasource ────────────────────────────────────────
final healthDatasourceProvider = Provider<HealthDatasource>((ref) {
  return HealthDatasource();
});

// ── Chunk Builder Service ────────────────────────────────────
final chunkBuilderServiceProvider = Provider<ChunkBuilderService>((ref) {
  final chunkRepo = ref.watch(chunkRepositoryProvider);
  final userId = ref.watch(userIdProvider) ?? 'local_user';
  final service = ChunkBuilderService();
  service.initialize(
    chunkRepository: chunkRepo,
    userId: userId,
    timezone: DateTime.now().timeZoneName,
  );
  return service;
});

// ── Dashboard State ──────────────────────────────────────────
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// Triggers a Health Connect → local DB sync for a given date.
/// Returns the total step count after syncing.
final healthSyncProvider = FutureProvider.autoDispose<int>((ref) async {
  final healthDs = ref.watch(healthDatasourceProvider);
  final chunkBuilder = ref.watch(chunkBuilderServiceProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = _formatDate(date);

  // Check if Health Connect permissions are available
  final hasPerms = await healthDs.hasPermissions();
  if (!hasPerms) {
    debugPrint('[HealthSync] No health permissions, skipping sync');
    return 0;
  }

  // Sync historical chunks from Health Connect into local DB
  // (The chunk builder uses upsert logic, so existing sensor data is preserved)
  final chunkRepo = ref.watch(chunkRepositoryProvider);

  // Sync historical chunks from Health Connect into local DB
  await chunkBuilder.fillHistoricalChunks(
    date: dateStr,
    healthDatasource: healthDs,
  );

  // Upload pending raw chunks and download marked chunks in the background.
  // This prevents the UI from hanging for 10 minutes if the server is unreachable or timing out.
  final syncRepo = ref.read(syncRepositoryProvider);
  final userId = ref.read(userIdProvider) ?? 'local_user';
  
  Future.microtask(() async {
    try {
      await syncRepo.processSyncQueue();
      await syncRepo.fetchAndSaveMarkedChunks(userId, dateStr);
      
      // If we got new data from the server, we might want to refresh the UI.
      // But since we are inside a provider, we can't easily invalidate here without a ref.
    } catch (e) {
      debugPrint('[HealthSync] Background sync failed: $e');
    }
  });

  // Read total steps using Health Connect's aggregation API for accuracy
  final totalSteps = await chunkBuilder.getTotalStepsFromHealthConnect(
    date: date,
    healthDatasource: healthDs,
  );

  debugPrint('[HealthSync] Total steps from HC aggregation: $totalSteps');
  return totalSteps;
});

/// Daily step count — reads from Health Connect directly for accuracy.
final dailyStepCountProvider = FutureProvider<int>((ref) async {
  // Wait for the sync to complete first, which also returns step count
  final syncResult = await ref.watch(healthSyncProvider.future);
  return syncResult;
});

/// Daily distance in kilometers.
final dailyDistanceProvider = FutureProvider<double>((ref) async {
  // Ensure sync has run first
  await ref.watch(healthSyncProvider.future);

  final healthDs = ref.watch(healthDatasourceProvider);
  final date = ref.watch(selectedDateProvider);
  final dayStart = DateTime(date.year, date.month, date.day);
  final now = DateTime.now();
  final end = now.isBefore(dayStart.add(const Duration(days: 1)))
      ? now
      : dayStart.add(const Duration(days: 1));

  final totalMeters = await healthDs.getTotalDistance(start: dayStart, end: end);
  return totalMeters / 1000.0; // Convert meters to kilometers
});

/// Daily active calories in kcal.
final dailyCaloriesProvider = FutureProvider<double>((ref) async {
  // Ensure sync has run first
  await ref.watch(healthSyncProvider.future);

  final healthDs = ref.watch(healthDatasourceProvider);
  final date = ref.watch(selectedDateProvider);
  final dayStart = DateTime(date.year, date.month, date.day);
  final now = DateTime.now();
  final end = now.isBefore(dayStart.add(const Duration(days: 1)))
      ? now
      : dayStart.add(const Duration(days: 1));

  final totalCalories = await healthDs.getTotalActiveCalories(start: dayStart, end: end);
  return totalCalories;
});

/// Daily average heart rate.
final dailyHeartRateProvider = FutureProvider<double>((ref) async {
  await ref.watch(healthSyncProvider.future);

  final healthDs = ref.watch(healthDatasourceProvider);
  final date = ref.watch(selectedDateProvider);
  final dayStart = DateTime(date.year, date.month, date.day);
  final now = DateTime.now();
  final end = now.isBefore(dayStart.add(const Duration(days: 1)))
      ? now
      : dayStart.add(const Duration(days: 1));

  return healthDs.getAverageHeartRate(start: dayStart, end: end);
});

/// Daily total flights climbed.
final dailyFlightsProvider = FutureProvider<int>((ref) async {
  await ref.watch(healthSyncProvider.future);

  final healthDs = ref.watch(healthDatasourceProvider);
  final date = ref.watch(selectedDateProvider);
  final dayStart = DateTime(date.year, date.month, date.day);
  final now = DateTime.now();
  final end = now.isBefore(dayStart.add(const Duration(days: 1)))
      ? now
      : dayStart.add(const Duration(days: 1));

  return healthDs.getTotalFlightsClimbed(start: dayStart, end: end);
});

/// Daily total calories burned.
final dailyTotalCaloriesProvider = FutureProvider<double>((ref) async {
  await ref.watch(healthSyncProvider.future);

  final healthDs = ref.watch(healthDatasourceProvider);
  final date = ref.watch(selectedDateProvider);
  final dayStart = DateTime(date.year, date.month, date.day);
  final now = DateTime.now();
  final end = now.isBefore(dayStart.add(const Duration(days: 1)))
      ? now
      : dayStart.add(const Duration(days: 1));

  return healthDs.getTotalCaloriesBurned(start: dayStart, end: end);
});

/// Daily sleep duration in minutes.
final dailySleepProvider = FutureProvider<int>((ref) async {
  await ref.watch(healthSyncProvider.future);

  final healthDs = ref.watch(healthDatasourceProvider);
  final date = ref.watch(selectedDateProvider);
  final dayStart = DateTime(date.year, date.month, date.day);
  final now = DateTime.now();
  final end = now.isBefore(dayStart.add(const Duration(days: 1)))
      ? now
      : dayStart.add(const Duration(days: 1));

  return healthDs.getTotalSleepDuration(start: dayStart, end: end);
});

/// Daily risk summary — reads from local DB (raw chunks since no server analysis yet).
final dailyRiskSummaryProvider =
    FutureProvider<Map<String, int>>((ref) async {
  final repo = ref.watch(chunkRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = _formatDate(date);

  // Ensure sync has run first
  await ref.watch(healthSyncProvider.future);

  // First check marked chunks (from backend analysis)
  final markedChunks = await repo.getMarkedChunksByDate(dateStr);
  if (markedChunks.isNotEmpty) {
    final summary = {'green': 0, 'yellow': 0, 'orange': 0, 'red': 0};
    for (final chunk in markedChunks) {
      final label = chunk['risk_label'] as String? ?? 'green';
      summary[label] = (summary[label] ?? 0) + 1;
    }
    return summary;
  }

  // If no marked chunks, show raw chunks as all green (not yet analyzed)
  final rawChunks = await repo.getRawChunksByDate(dateStr);
  return {
    'green': rawChunks.length,
    'yellow': 0,
    'orange': 0,
    'red': 0,
  };
});

/// All raw chunks for the selected date (for chunk explorer grid).
final dailyRawChunksProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(chunkRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = _formatDate(date);
  // Ensure sync has run first
  await ref.watch(healthSyncProvider.future);
  return repo.getRawChunksByDate(dateStr);
});

/// All marked chunks for the selected date (for fraud log).
final dailyMarkedChunksProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(chunkRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = _formatDate(date);
  return repo.getMarkedChunksByDate(dateStr);
});

/// Chunk detail by ID.
final chunkDetailProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, chunkId) async {
  final repo = ref.watch(chunkRepositoryProvider);
  return repo.getChunkDetail(chunkId);
});

String _formatDate(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
