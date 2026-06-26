import 'package:json_annotation/json_annotation.dart';

part 'api_models.g.dart';

/// Device registration request.
@JsonSerializable()
class DeviceRegistrationRequest {
  final String deviceId;
  final String platform;
  final String osVersion;
  final String appVersion;
  final String deviceModel;
  final Map<String, dynamic> hardwareFeatures;

  const DeviceRegistrationRequest({
    required this.deviceId,
    required this.platform,
    required this.osVersion,
    required this.appVersion,
    required this.deviceModel,
    required this.hardwareFeatures,
  });

  factory DeviceRegistrationRequest.fromJson(Map<String, dynamic> json) =>
      _$DeviceRegistrationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$DeviceRegistrationRequestToJson(this);
}

/// Authentication response.
@JsonSerializable()
class AuthResponse {
  final String userId;
  final String jwtToken;
  final String refreshToken;

  const AuthResponse({
    required this.userId,
    required this.jwtToken,
    required this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);
}

/// Batch upload response.
@JsonSerializable()
class BatchUploadResponse {
  final int insertedCount;
  final List<String> chunkIds;
  final List<String>? errors;

  const BatchUploadResponse({
    required this.insertedCount,
    required this.chunkIds,
    this.errors,
  });

  factory BatchUploadResponse.fromJson(Map<String, dynamic> json) =>
      _$BatchUploadResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BatchUploadResponseToJson(this);
}

/// Fraud analysis request.
@JsonSerializable()
class FraudAnalysisRequest {
  final String userId;
  final String date;
  final List<int>? chunkIndices;

  const FraudAnalysisRequest({
    required this.userId,
    required this.date,
    this.chunkIndices,
  });

  factory FraudAnalysisRequest.fromJson(Map<String, dynamic> json) =>
      _$FraudAnalysisRequestFromJson(json);

  Map<String, dynamic> toJson() => _$FraudAnalysisRequestToJson(this);
}

/// Fraud analysis response.
@JsonSerializable()
class FraudAnalysisResponse {
  final String analysisId;
  final String status;
  final String? estimatedCompletion;

  const FraudAnalysisResponse({
    required this.analysisId,
    required this.status,
    this.estimatedCompletion,
  });

  factory FraudAnalysisResponse.fromJson(Map<String, dynamic> json) =>
      _$FraudAnalysisResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FraudAnalysisResponseToJson(this);
}

/// Fraud summary response.
@JsonSerializable()
class FraudSummaryResponse {
  final String date;
  final int totalChunks;
  final int greenCount;
  final int yellowCount;
  final int orangeCount;
  final int redCount;
  final List<String> topFlags;
  final String? riskTrend;

  const FraudSummaryResponse({
    required this.date,
    required this.totalChunks,
    required this.greenCount,
    required this.yellowCount,
    required this.orangeCount,
    required this.redCount,
    required this.topFlags,
    this.riskTrend,
  });

  factory FraudSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$FraudSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FraudSummaryResponseToJson(this);
}

/// Flag review request.
@JsonSerializable()
class FlagReviewRequest {
  final String chunkId;
  final String reviewerId;
  final String notes;
  final String status;

  const FlagReviewRequest({
    required this.chunkId,
    required this.reviewerId,
    required this.notes,
    required this.status,
  });

  factory FlagReviewRequest.fromJson(Map<String, dynamic> json) =>
      _$FlagReviewRequestFromJson(json);

  Map<String, dynamic> toJson() => _$FlagReviewRequestToJson(this);
}
