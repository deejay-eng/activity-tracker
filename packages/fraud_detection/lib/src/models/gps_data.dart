import 'package:json_annotation/json_annotation.dart';

part 'gps_data.g.dart';

/// A single GPS data point.
@JsonSerializable()
class GpsPoint {
  final double latitude;
  final double longitude;
  final double? altitude;
  final double? accuracy;
  final double? speed; // m/s
  final double? bearing;
  final DateTime timestamp;

  const GpsPoint({
    required this.latitude,
    required this.longitude,
    this.altitude,
    this.accuracy,
    this.speed,
    this.bearing,
    required this.timestamp,
  });

  factory GpsPoint.fromJson(Map<String, dynamic> json) =>
      _$GpsPointFromJson(json);

  Map<String, dynamic> toJson() => _$GpsPointToJson(this);

  /// Whether the speed indicates vehicle movement (>5 m/s).
  bool get isVehicleSpeed => (speed ?? 0) > 5.0;

  /// Whether the point is stationary (speed < 0.5 m/s).
  bool get isStationary => (speed ?? 0) < 0.5;
}

/// Aggregated GPS data for a 5-minute chunk.
@JsonSerializable()
class ChunkGpsData {
  final List<GpsPoint> points;
  final double? totalDistanceMeters;
  final double? avgSpeed;
  final double? maxSpeed;

  const ChunkGpsData({
    required this.points,
    this.totalDistanceMeters,
    this.avgSpeed,
    this.maxSpeed,
  });

  factory ChunkGpsData.fromJson(Map<String, dynamic> json) =>
      _$ChunkGpsDataFromJson(json);

  Map<String, dynamic> toJson() => _$ChunkGpsDataToJson(this);

  /// Whether GPS data is available.
  bool get hasData => points.isNotEmpty;

  /// Whether any point indicates vehicle speed.
  bool get hasVehicleSpeed => points.any((p) => p.isVehicleSpeed);
}
