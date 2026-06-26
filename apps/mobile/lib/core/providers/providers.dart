import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../../data/database/app_database.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/chunk_repository.dart';
import '../../data/repositories/sync_repository.dart';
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

// ── Dashboard State ──────────────────────────────────────────
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// Daily step count — computed from chunk repository.
final dailyStepCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(chunkRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = _formatDate(date);
  final chunks = await repo.getRawChunksByDate(dateStr);

  int totalSteps = 0;
  for (final chunk in chunks) {
    final data = chunk['health_data_json'];
    if (data != null && data is Map) {
      totalSteps += (data['totalSteps'] as int?) ?? 0;
    }
  }
  return totalSteps;
});

/// Daily risk summary.
final dailyRiskSummaryProvider =
    FutureProvider<Map<String, int>>((ref) async {
  final repo = ref.watch(chunkRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  final dateStr = _formatDate(date);
  final chunks = await repo.getMarkedChunksByDate(dateStr);

  final summary = {'green': 0, 'yellow': 0, 'orange': 0, 'red': 0};
  for (final chunk in chunks) {
    final label = chunk['risk_label'] as String? ?? 'green';
    summary[label] = (summary[label] ?? 0) + 1;
  }
  return summary;
});

String _formatDate(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
