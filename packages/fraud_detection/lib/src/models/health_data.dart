import 'package:json_annotation/json_annotation.dart';

part 'health_data.g.dart';

/// Represents a single health record from Health Connect or HealthKit.
@JsonSerializable()
class HealthRecord {
  final String type; // STEPS, DISTANCE, HEART_RATE, etc.
  final double value;
  final String unit;
  final DateTime startTime;
  final DateTime endTime;
  final String? sourceApp;
  final String? sourceDevice;
  final String? recordingMethod;
  final DateTime? lastModifiedTime;

  const HealthRecord({
    required this.type,
    required this.value,
    required this.unit,
    required this.startTime,
    required this.endTime,
    this.sourceApp,
    this.sourceDevice,
    this.recordingMethod,
    this.lastModifiedTime,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) =>
      _$HealthRecordFromJson(json);

  Map<String, dynamic> toJson() => _$HealthRecordToJson(this);
}

/// Aggregated health data for a 5-minute chunk.
@JsonSerializable()
class ChunkHealthData {
  final int totalSteps;
  final double totalDistanceMeters;
  final double? avgHeartRate;
  final double? maxHeartRate;
  final double? minHeartRate;
  final double activeCalories;
  final double? floorsClimbed;
  final bool? sleepDetected;
  final List<HealthRecord> rawRecords;

  const ChunkHealthData({
    required this.totalSteps,
    required this.totalDistanceMeters,
    this.avgHeartRate,
    this.maxHeartRate,
    this.minHeartRate,
    required this.activeCalories,
    this.floorsClimbed,
    this.sleepDetected,
    required this.rawRecords,
  });

  factory ChunkHealthData.fromJson(Map<String, dynamic> json) =>
      _$ChunkHealthDataFromJson(json);

  Map<String, dynamic> toJson() => _$ChunkHealthDataToJson(this);

  /// Steps per minute for the chunk (5-minute window).
  double get stepsPerMinute => totalSteps / 5.0;

  /// Whether there are any steps recorded.
  bool get hasSteps => totalSteps > 0;
}
