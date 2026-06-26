/// Application-wide constants for the Fake Step Detector.
class AppConstants {
  AppConstants._();

  // ── App Info ────────────────────────────────────────────────
  static const String appName = 'Fake Step Detector';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String fraudEngineVersion = '1.0.0';

  // ── Chunking ───────────────────────────────────────────────
  /// 288 five-minute chunks per day (24h × 60min / 5min = 288).
  static const int chunksPerDay = 288;

  /// Duration of each chunk in minutes.
  static const int chunkDurationMinutes = 5;

  /// Duration of each chunk in seconds.
  static const int chunkDurationSeconds = 300;

  // ── Data Collection Intervals ──────────────────────────────
  /// Health data fetch interval in minutes.
  static const int healthFetchIntervalMinutes = 15;

  /// GPS sampling interval in seconds (when moving).
  static const int gpsSamplingIntervalSeconds = 10;

  /// Activity recognition interval in seconds.
  static const int activityRecognitionIntervalSeconds = 30;

  /// Battery check interval in minutes.
  static const int batteryCheckIntervalMinutes = 5;

  /// Sensor sampling rate in Hz.
  static const int sensorSamplingRateHz = 50;

  /// Barometer sampling rate in Hz.
  static const int barometerSamplingRateHz = 1;

  // ── Sensor Batch Config ────────────────────────────────────
  /// Sensor batch interval in seconds.
  static const int sensorBatchIntervalSeconds = 5;

  // ── Sync ───────────────────────────────────────────────────
  /// Default sync interval in minutes.
  static const int defaultSyncIntervalMinutes = 15;

  /// Maximum retry attempts for failed uploads.
  static const int maxSyncRetryAttempts = 5;

  /// Retry delay base in seconds (exponential backoff).
  static const int retryDelayBaseSeconds = 30;

  // ── Risk Score Thresholds ──────────────────────────────────
  static const int greenThreshold = 30;
  static const int yellowThreshold = 60;
  static const int orangeThreshold = 85;

  // ── Tier Max Scores ────────────────────────────────────────
  static const int tier1Max = 50;
  static const int tier2Max = 30;
  static const int tier3Max = 15;
  static const int tier4Max = 20;
  static const int tier5Max = 25;

  // ── Physical Impossibility Thresholds ──────────────────────
  static const int maxCadenceSPM = 220;
  static const int burstStepThreshold = 500;
  static const int burstWindowSeconds = 15;
  static const int maxContinuousHours = 24;
  static const int maxDailySteps = 100000;

  // ── Feature Flags ──────────────────────────────────────────
  static const bool enablePlayIntegrity = false;
  static const bool enableAppAttest = false;

  // ── Storage Keys ───────────────────────────────────────────
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyDeviceId = 'device_id';
  static const String keySyncInterval = 'sync_interval';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyFraudAlertsEnabled = 'fraud_alerts_enabled';
  static const String keyLastSyncTime = 'last_sync_time';
  static const String keyHmacSecret = 'hmac_secret';
}
