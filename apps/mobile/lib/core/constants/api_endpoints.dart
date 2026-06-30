/// API endpoint strings for the Fake Step Detector backend.
class ApiEndpoints {
  ApiEndpoints._();

  /// Base URL for the backend API.
  /// Use your PC's local WiFi IP so the phone can reach the server.
  /// Change this to your production URL when deploying.
  static const String baseUrl = 'http://172.23.12.103:8000';

  /// API version prefix.
  static const String apiPrefix = '/api/v1';

  // ── Auth ────────────────────────────────────────────────────
  static const String register = '$apiPrefix/auth/register';
  static const String login = '$apiPrefix/auth/login';
  static const String refreshToken = '$apiPrefix/auth/refresh';
  static const String logout = '$apiPrefix/auth/logout';

  // ── Device ──────────────────────────────────────────────────
  static const String registerDevice = '$apiPrefix/devices/register';
  static const String deviceInfo = '$apiPrefix/devices/info';
  static const String deviceHeartbeat = '$apiPrefix/devices/heartbeat';

  // ── Chunks ──────────────────────────────────────────────────
  static const String uploadRawChunks = '$apiPrefix/chunks/raw/batch';
  static const String uploadMarkedChunks = '$apiPrefix/chunks/marked/batch';
  static const String batchUploadChunks = '$apiPrefix/chunks/batch';
  static const String getChunksByDate = '$apiPrefix/chunks'; // ?date=YYYY-MM-DD
  static const String getChunkById = '$apiPrefix/chunks'; // /{chunkId}

  // ── Fraud ───────────────────────────────────────────────────
  static const String fraudSummary = '$apiPrefix/fraud/summary';
  static const String fraudFlagsByDate = '$apiPrefix/fraud/flags'; // ?date=YYYY-MM-DD
  static const String fraudStats = '$apiPrefix/fraud/stats';

  // ── Sync ────────────────────────────────────────────────────
  static const String syncStatus = '$apiPrefix/sync/status';
  static const String syncAck = '$apiPrefix/sync/ack';

  // ── Admin ───────────────────────────────────────────────────
  static const String adminGlobalStats = '$apiPrefix/admin/stats';
  static const String adminFlaggedUsers = '$apiPrefix/admin/flagged-users';
  static const String adminReviewQueue = '$apiPrefix/admin/review-queue';
  static const String adminReviewChunk = '$apiPrefix/admin/review'; // /{chunkId}

  // ── Health Check ────────────────────────────────────────────
  static const String healthCheck = '/health';
}
