import 'dart:async';

/// Activity recognition datasource.
///
/// Detects user activity type (STILL, WALKING, RUNNING, IN_VEHICLE, ON_BICYCLE)
/// for cross-modal fraud detection. Uses platform-specific APIs via method channels.
///
/// On Android: Uses Google Activity Recognition API.
/// On iOS: Uses CMMotionActivityManager.
///
/// Note: This is a simplified implementation that derives activity from
/// pedometer status and sensor data. For production, integrate platform-specific
/// activity recognition APIs via method channels.
class ActivityDatasource {
  Timer? _pollingTimer;
  final List<Map<String, dynamic>> _activityBuffer = [];
  String _currentActivity = 'UNKNOWN';
  int _currentConfidence = 0;
  bool _isTracking = false;

  /// Start tracking activity.
  ///
  /// Polls activity status every 30 seconds.
  void startTracking() {
    if (_isTracking) return;
    _isTracking = true;

    _pollingTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _recordActivity(),
    );

    // Record initial activity
    _recordActivity();
  }

  /// Stop tracking activity.
  void stopTracking() {
    _isTracking = false;
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  /// Record current activity snapshot.
  void _recordActivity() {
    _activityBuffer.add({
      'type': _currentActivity,
      'confidence': _currentConfidence,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Update activity from external source (e.g., sensor analysis).
  ///
  /// This allows the background service to update activity based on
  /// sensor data analysis when platform activity recognition is unavailable.
  void updateActivity(String type, int confidence) {
    _currentActivity = type;
    _currentConfidence = confidence.clamp(0, 100);
  }

  /// Flush and return buffered activity events.
  List<Map<String, dynamic>> flushBuffer() {
    final events = List<Map<String, dynamic>>.from(_activityBuffer);
    _activityBuffer.clear();
    return events;
  }

  /// Current detected activity type.
  String get currentActivity => _currentActivity;

  /// Current activity detection confidence (0-100).
  int get currentConfidence => _currentConfidence;

  /// Whether activity tracking is active.
  bool get isTracking => _isTracking;

  /// Infer activity from accelerometer magnitude variance.
  ///
  /// This is a simplified heuristic:
  /// - Very low variance → STILL
  /// - Low variance → WALKING
  /// - Medium variance → RUNNING
  /// - High variance + low frequency → IN_VEHICLE
  static String inferActivityFromAccel(double magnitudeVariance, double avgSpeed) {
    if (avgSpeed > 10) return 'IN_VEHICLE'; // >36 km/h
    if (avgSpeed > 5) return 'ON_BICYCLE'; // >18 km/h
    if (magnitudeVariance < 0.1) return 'STILL';
    if (magnitudeVariance < 2.0) return 'WALKING';
    if (magnitudeVariance < 8.0) return 'RUNNING';
    return 'UNKNOWN';
  }

  /// Dispose resources.
  void dispose() {
    stopTracking();
    _activityBuffer.clear();
  }
}
