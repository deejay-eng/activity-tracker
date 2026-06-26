import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart';
import 'health_data.dart';
import 'sensor_data.dart';
import 'gps_data.dart';
import 'device_info.dart';
import 'fraud_flags.dart';
import 'risk_score.dart';

part 'chunk_data.g.dart';

/// Activity recognition event.
@JsonSerializable()
class ActivityEvent {
  final String type; // STILL, WALKING, RUNNING, IN_VEHICLE, ON_BICYCLE, etc.
  final int confidence; // 0-100
  final DateTime timestamp;

  const ActivityEvent({
    required this.type,
    required this.confidence,
    required this.timestamp,
  });

  factory ActivityEvent.fromJson(Map<String, dynamic> json) =>
      _$ActivityEventFromJson(json);

  Map<String, dynamic> toJson() => _$ActivityEventToJson(this);
}

/// Raw chunk — stores data exactly as received, NEVER modified or deleted.
///
/// This is the immutable, append-only collection. All step data must be
/// preserved in this collection regardless of fraud risk score.
@JsonSerializable()
class RawChunk {
  final String chunkId;
  final String userId;
  final String date; // YYYY-MM-DD
  final int chunkIndex; // 0-287
  final DateTime chunkStartTime;
  final DateTime chunkEndTime;
  final String timezone;
  final ChunkHealthData? rawHealthData;
  final ChunkSensorData? rawSensorData;
  final ChunkGpsData? rawGpsData;
  final List<ActivityEvent>? rawActivityData;
  final DeviceInfo? deviceInfo;
  final List<String> dataSources;
  final DateTime? receivedAt;
  final String syncStatus; // "pending" / "synced" / "failed"
  final String? hmacSignature; // HMAC-SHA256 for tamper detection

  const RawChunk({
    required this.chunkId,
    required this.userId,
    required this.date,
    required this.chunkIndex,
    required this.chunkStartTime,
    required this.chunkEndTime,
    required this.timezone,
    this.rawHealthData,
    this.rawSensorData,
    this.rawGpsData,
    this.rawActivityData,
    this.deviceInfo,
    this.dataSources = const [],
    this.receivedAt,
    this.syncStatus = 'pending',
    this.hmacSignature,
  });

  factory RawChunk.fromJson(Map<String, dynamic> json) =>
      _$RawChunkFromJson(json);

  Map<String, dynamic> toJson() => _$RawChunkToJson(this);

  /// Creates an empty chunk for a given time window (no data recorded).
  factory RawChunk.empty({
    required String userId,
    required String date,
    required int chunkIndex,
    required DateTime chunkStartTime,
    required DateTime chunkEndTime,
    required String timezone,
  }) {
    return RawChunk(
      chunkId: const Uuid().v4(),
      userId: userId,
      date: date,
      chunkIndex: chunkIndex,
      chunkStartTime: chunkStartTime,
      chunkEndTime: chunkEndTime,
      timezone: timezone,
      rawHealthData: const ChunkHealthData(
        totalSteps: 0,
        totalDistanceMeters: 0,
        activeCalories: 0,
        rawRecords: [],
      ),
      rawSensorData: const ChunkSensorData(
        accelSamples: [],
        gyroSamples: [],
        magSamples: [],
        pressureSamples: [],
      ),
      rawGpsData: const ChunkGpsData(points: []),
      rawActivityData: const [],
      dataSources: const [],
    );
  }
}

/// Marked chunk — stores computed risk scores and flags.
///
/// References a raw chunk but contains only analysis results.
/// The raw data is NEVER deleted, regardless of the risk score.
@JsonSerializable()
class MarkedChunk {
  final String chunkId; // References RawChunk.chunkId
  final String userId;
  final String date;
  final int chunkIndex;
  final DateTime chunkStartTime;
  final DateTime chunkEndTime;
  final String timezone;
  final RiskScore riskScore;
  final FraudFlags flags;
  final bool rawDataRetained; // ALWAYS true

  const MarkedChunk({
    required this.chunkId,
    required this.userId,
    required this.date,
    required this.chunkIndex,
    required this.chunkStartTime,
    required this.chunkEndTime,
    required this.timezone,
    required this.riskScore,
    required this.flags,
    this.rawDataRetained = true, // Enforced: always true
  });

  factory MarkedChunk.fromJson(Map<String, dynamic> json) =>
      _$MarkedChunkFromJson(json);

  Map<String, dynamic> toJson() => _$MarkedChunkToJson(this);
}
