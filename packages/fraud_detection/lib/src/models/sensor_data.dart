import 'package:json_annotation/json_annotation.dart';

part 'sensor_data.g.dart';

/// A single 3-axis sensor reading.
@JsonSerializable()
class SensorSample {
  final double x;
  final double y;
  final double z;
  final DateTime timestamp;

  const SensorSample({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
  });

  factory SensorSample.fromJson(Map<String, dynamic> json) =>
      _$SensorSampleFromJson(json);

  Map<String, dynamic> toJson() => _$SensorSampleToJson(this);

  /// Magnitude of the 3-axis vector.
  double get magnitude =>
      (x * x + y * y + z * z).clamp(0, double.infinity);
}

/// A single barometric pressure reading.
@JsonSerializable()
class PressureSample {
  final double pressure; // hPa
  final DateTime timestamp;

  const PressureSample({
    required this.pressure,
    required this.timestamp,
  });

  factory PressureSample.fromJson(Map<String, dynamic> json) =>
      _$PressureSampleFromJson(json);

  Map<String, dynamic> toJson() => _$PressureSampleToJson(this);
}

/// Aggregated sensor data for a 5-minute chunk.
@JsonSerializable()
class ChunkSensorData {
  final List<SensorSample> accelSamples;
  final List<SensorSample> gyroSamples;
  final List<SensorSample> magSamples;
  final List<PressureSample> pressureSamples;
  final int? stepCounterValue; // Cumulative since boot
  final int? stepDetectorCount; // Per-step events in this chunk
  final int? batteryLevel; // 0-100
  final bool? isCharging;
  final List<double>? gravityVector; // [x, y, z]

  const ChunkSensorData({
    required this.accelSamples,
    required this.gyroSamples,
    required this.magSamples,
    required this.pressureSamples,
    this.stepCounterValue,
    this.stepDetectorCount,
    this.batteryLevel,
    this.isCharging,
    this.gravityVector,
  });

  factory ChunkSensorData.fromJson(Map<String, dynamic> json) =>
      _$ChunkSensorDataFromJson(json);

  Map<String, dynamic> toJson() => _$ChunkSensorDataToJson(this);

  /// Whether accelerometer data is available.
  bool get hasAccelData => accelSamples.isNotEmpty;

  /// Whether gyroscope data is available.
  bool get hasGyroData => gyroSamples.isNotEmpty;

  /// Whether barometer data is available.
  bool get hasBarometerData => pressureSamples.isNotEmpty;

  /// Whether hardware step counter data is available.
  bool get hasHardwareStepCounter => stepCounterValue != null;
}
