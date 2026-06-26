import 'dart:async';
import 'package:pedometer/pedometer.dart';

/// Wrapper around the pedometer package for hardware step counter.
///
/// Provides cumulative step count since boot and per-step detection events.
/// Hardware step counter data is used for cross-modal fraud detection
/// (Tier 4: hardware mismatch check).
class PedometerDatasource {
  StreamSubscription<StepCount>? _stepCountSub;
  StreamSubscription<PedestrianStatus>? _pedestrianSub;

  int _cumulativeSteps = 0;
  int _chunkStepEvents = 0;
  String _pedestrianStatus = 'unknown';
  DateTime? _lastStepTime;

  /// Start listening to the hardware step counter.
  void startListening() {
    // Step count stream — cumulative since boot
    _stepCountSub = Pedometer.stepCountStream.listen(
      (event) {
        _cumulativeSteps = event.steps;
        _lastStepTime = event.timeStamp;
        _chunkStepEvents++;
      },
      onError: (error) {
        // Hardware step counter not available — graceful degradation
      },
    );

    // Pedestrian status stream (walking, stopped, unknown)
    _pedestrianSub = Pedometer.pedestrianStatusStream.listen(
      (event) {
        _pedestrianStatus = event.status;
      },
      onError: (error) {
        _pedestrianStatus = 'unavailable';
      },
    );
  }

  /// Stop listening to the hardware step counter.
  void stopListening() {
    _stepCountSub?.cancel();
    _pedestrianSub?.cancel();
    _stepCountSub = null;
    _pedestrianSub = null;
  }

  /// Get current step counter data and reset chunk counter.
  Map<String, dynamic> flushData() {
    final data = {
      'stepCounterValue': _cumulativeSteps,
      'stepDetectorCount': _chunkStepEvents,
      'pedestrianStatus': _pedestrianStatus,
      'lastStepTime': _lastStepTime?.toIso8601String(),
    };

    // Reset per-chunk counter
    _chunkStepEvents = 0;

    return data;
  }

  /// Current cumulative step count.
  int get cumulativeSteps => _cumulativeSteps;

  /// Steps detected in current chunk window.
  int get chunkStepEvents => _chunkStepEvents;

  /// Current pedestrian status.
  String get pedestrianStatus => _pedestrianStatus;

  /// Whether hardware step counter is available.
  bool get isAvailable => _cumulativeSteps > 0 || _chunkStepEvents > 0;

  /// Dispose all resources.
  void dispose() {
    stopListening();
  }
}
