import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

import '../../utils/sensor_aggregator.dart';

/// Wrapper around sensors_plus for reading accelerometer, gyroscope, and magnetometer.
///
/// Samples at 50Hz (accelerometer, gyroscope, magnetometer) and 1Hz (barometer).
/// Batches readings every 5 seconds for efficient processing.
class SensorDatasource {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  StreamSubscription<MagnetometerEvent>? _magSub;
  StreamSubscription<BarometerEvent>? _baroSub;

  // Buffers for current collection window
  final List<Map<String, dynamic>> _accelBuffer = [];
  final List<Map<String, dynamic>> _gyroBuffer = [];
  final List<Map<String, dynamic>> _magBuffer = [];
  final List<Map<String, dynamic>> _pressureBuffer = [];

  // Computed gravity vector (low-pass filtered accelerometer)
  double _gravityX = 0;
  double _gravityY = 0;
  double _gravityZ = 9.81;
  static const double _alpha = 0.8; // Low-pass filter coefficient

  bool _isListening = false;

  /// Start listening to all sensors.
  void startListening() {
    if (_isListening) return;
    _isListening = true;

    // Accelerometer at ~50Hz (20ms interval)
    _accelSub = accelerometerEventStream(
      samplingPeriod: const Duration(milliseconds: 20),
    ).listen((event) {
      _accelBuffer.add({
        'x': event.x,
        'y': event.y,
        'z': event.z,
        'timestamp': DateTime.now().toIso8601String(),
      });

      // Update gravity vector via low-pass filter
      _gravityX = _alpha * _gravityX + (1 - _alpha) * event.x;
      _gravityY = _alpha * _gravityY + (1 - _alpha) * event.y;
      _gravityZ = _alpha * _gravityZ + (1 - _alpha) * event.z;
    });

    // Gyroscope at ~50Hz
    _gyroSub = gyroscopeEventStream(
      samplingPeriod: const Duration(milliseconds: 20),
    ).listen((event) {
      _gyroBuffer.add({
        'x': event.x,
        'y': event.y,
        'z': event.z,
        'timestamp': DateTime.now().toIso8601String(),
      });
    });

    // Magnetometer at ~50Hz
    _magSub = magnetometerEventStream(
      samplingPeriod: const Duration(milliseconds: 20),
    ).listen((event) {
      _magBuffer.add({
        'x': event.x,
        'y': event.y,
        'z': event.z,
        'timestamp': DateTime.now().toIso8601String(),
      });
    });

    // Barometer at ~1Hz
    _baroSub = barometerEventStream(
      samplingPeriod: const Duration(seconds: 1),
    ).listen((event) {
      _pressureBuffer.add({
        'pressure': event.pressure,
        'timestamp': DateTime.now().toIso8601String(),
      });
    });
  }

  /// Stop listening to all sensors.
  void stopListening() {
    _isListening = false;
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _magSub?.cancel();
    _baroSub?.cancel();
    _accelSub = null;
    _gyroSub = null;
    _magSub = null;
    _baroSub = null;
  }

  /// Flush and return all buffered data since the last flush.
  ///
  /// This drains the buffers and returns the collected sensor data.
  Map<String, dynamic> flushBuffers() {
    final accelSamples = List<Map<String, dynamic>>.from(_accelBuffer);
    final gyroSamples = List<Map<String, dynamic>>.from(_gyroBuffer);
    final magSamples = List<Map<String, dynamic>>.from(_magBuffer);
    final pressureSamples = List<Map<String, dynamic>>.from(_pressureBuffer);

    final data = {
      'accelSamples': accelSamples,
      'gyroSamples': gyroSamples,
      'magSamples': magSamples,
      'pressureSamples': pressureSamples,
      'gravityVector': [_gravityX, _gravityY, _gravityZ],
      
      // Compute and include aggregated stats
      'accel_stats': SensorAggregator.computeStats(accelSamples),
      'gyro_stats': SensorAggregator.computeStats(gyroSamples),
      'mag_stats': SensorAggregator.computeStats(magSamples),
      'baro_stats': SensorAggregator.compute1DStats(pressureSamples, 'pressure'),
      
      // Compute and include windowed timeseries
      'accel_timeseries': SensorAggregator.computeWindowedTimeseries(accelSamples),
      'gyro_timeseries': SensorAggregator.computeWindowedTimeseries(gyroSamples),
      'mag_timeseries': SensorAggregator.computeWindowedTimeseries(magSamples),
      'baro_timeseries': SensorAggregator.compute1DWindowedTimeseries(pressureSamples, 'pressure'),
    };

    // Clear buffers
    _accelBuffer.clear();
    _gyroBuffer.clear();
    _magBuffer.clear();
    _pressureBuffer.clear();

    return data;
  }

  /// Get the current gravity vector.
  List<double> get gravityVector => [_gravityX, _gravityY, _gravityZ];

  /// Check if gravity vector is suspiciously static (anti-fraud signal).
  ///
  /// During genuine walking, gravity vector should show oscillation.
  /// A static gravity vector during reported steps is a red flag.
  bool isGravityStatic({double threshold = 0.05}) {
    if (_accelBuffer.length < 50) return false;

    // Check variance of recent accelerometer readings
    final recentSamples = _accelBuffer.length > 100
        ? _accelBuffer.sublist(_accelBuffer.length - 100)
        : _accelBuffer;

    double sumVarX = 0, sumVarY = 0, sumVarZ = 0;
    double meanX = 0, meanY = 0, meanZ = 0;

    for (final s in recentSamples) {
      meanX += s['x'] as double;
      meanY += s['y'] as double;
      meanZ += s['z'] as double;
    }
    meanX /= recentSamples.length;
    meanY /= recentSamples.length;
    meanZ /= recentSamples.length;

    for (final s in recentSamples) {
      sumVarX += pow((s['x'] as double) - meanX, 2);
      sumVarY += pow((s['y'] as double) - meanY, 2);
      sumVarZ += pow((s['z'] as double) - meanZ, 2);
    }

    final varMag = (sumVarX + sumVarY + sumVarZ) / recentSamples.length;
    return varMag < threshold;
  }

  /// Whether sensors are currently active.
  bool get isListening => _isListening;

  /// Current buffer sizes.
  Map<String, int> get bufferSizes => {
        'accel': _accelBuffer.length,
        'gyro': _gyroBuffer.length,
        'mag': _magBuffer.length,
        'pressure': _pressureBuffer.length,
      };

  /// Dispose all resources.
  void dispose() {
    stopListening();
    _accelBuffer.clear();
    _gyroBuffer.clear();
    _magBuffer.clear();
    _pressureBuffer.clear();
  }
}
