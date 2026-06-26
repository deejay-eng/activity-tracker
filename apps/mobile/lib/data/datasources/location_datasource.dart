import 'dart:async';
import 'package:geolocator/geolocator.dart';

/// Wrapper around Geolocator for GPS data collection.
///
/// Collects GPS positions every 10 seconds when the user is moving.
/// Provides speed, bearing, and accuracy for cross-modal fraud checks.
class LocationDatasource {
  StreamSubscription<Position>? _positionSub;
  final List<Map<String, dynamic>> _positionBuffer = [];
  bool _isTracking = false;

  /// Request location permissions.
  Future<bool> requestPermissions() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return false;
      }

      if (permission == LocationPermission.deniedForever) return false;

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Check if location permissions are granted.
  Future<bool> hasPermissions() async {
    try {
      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      return false;
    }
  }

  /// Start tracking location with periodic updates.
  void startTracking() {
    if (_isTracking) return;
    _isTracking = true;

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // Minimum 5 meters between updates
      timeLimit: Duration(seconds: 10),
    );

    _positionSub = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
      (position) {
        _positionBuffer.add({
          'latitude': position.latitude,
          'longitude': position.longitude,
          'altitude': position.altitude,
          'accuracy': position.accuracy,
          'speed': position.speed,
          'bearing': position.heading,
          'timestamp': position.timestamp.toIso8601String(),
        });
      },
      onError: (error) {
        // Silently handle location errors — graceful degradation
      },
    );
  }

  /// Stop tracking location.
  void stopTracking() {
    _isTracking = false;
    _positionSub?.cancel();
    _positionSub = null;
  }

  /// Get current position (single shot).
  Future<Map<String, dynamic>?> getCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'altitude': position.altitude,
        'accuracy': position.accuracy,
        'speed': position.speed,
        'bearing': position.heading,
        'timestamp': position.timestamp.toIso8601String(),
      };
    } catch (e) {
      return null;
    }
  }

  /// Flush and return all buffered positions since last flush.
  Map<String, dynamic> flushBuffer() {
    final points = List<Map<String, dynamic>>.from(_positionBuffer);
    _positionBuffer.clear();

    if (points.isEmpty) {
      return {
        'points': <Map<String, dynamic>>[],
        'totalDistanceMeters': null,
        'avgSpeed': null,
        'maxSpeed': null,
      };
    }

    // Compute summary statistics
    double totalDistance = 0;
    double maxSpeed = 0;
    double sumSpeed = 0;
    int speedCount = 0;

    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      totalDistance += Geolocator.distanceBetween(
        prev['latitude'] as double,
        prev['longitude'] as double,
        curr['latitude'] as double,
        curr['longitude'] as double,
      );
    }

    for (final p in points) {
      final speed = p['speed'] as double? ?? 0;
      if (speed >= 0) {
        sumSpeed += speed;
        speedCount++;
        if (speed > maxSpeed) maxSpeed = speed;
      }
    }

    return {
      'points': points,
      'totalDistanceMeters': totalDistance,
      'avgSpeed': speedCount > 0 ? sumSpeed / speedCount : null,
      'maxSpeed': maxSpeed,
    };
  }

  /// Whether GPS is currently tracking.
  bool get isTracking => _isTracking;

  /// Current buffer size.
  int get bufferSize => _positionBuffer.length;

  /// Dispose all resources.
  void dispose() {
    stopTracking();
    _positionBuffer.clear();
  }
}
