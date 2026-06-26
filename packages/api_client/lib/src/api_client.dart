import 'package:dio/dio.dart';
import 'interceptors/auth_interceptor.dart';
import 'models/api_models.dart';

/// API client for the Fake Step Detector backend.
///
/// Provides typed methods for all backend API endpoints.
class FakeStepDetectorApiClient {
  late final Dio _dio;
  late final AuthInterceptor _authInterceptor;

  /// Base URL for the API server.
  final String baseUrl;

  FakeStepDetectorApiClient({
    required this.baseUrl,
  }) {
    _authInterceptor = AuthInterceptor(
      onRefresh: (refreshToken) async {
        final response = await _dio.post(
          '/api/v1/auth/refresh',
          data: {'refresh_token': refreshToken},
        );
        return {
          'access_token': response.data['jwt_token'],
          'refresh_token': response.data['refresh_token'],
        };
      },
    );

    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ))
      ..interceptors.add(_authInterceptor)
      ..interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));
  }

  /// Set authentication tokens after registration or refresh.
  void setTokens({
    required String accessToken,
    required String refreshToken,
  }) {
    _authInterceptor.setTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //                        AUTH ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// Register a new device and get authentication tokens.
  Future<AuthResponse> register(DeviceRegistrationRequest request) async {
    final response = await _dio.post(
      '/api/v1/auth/register',
      data: request.toJson(),
    );
    final auth = AuthResponse.fromJson(response.data);
    setTokens(accessToken: auth.jwtToken, refreshToken: auth.refreshToken);
    return auth;
  }

  /// Refresh the authentication token.
  Future<AuthResponse> refreshToken(String refreshToken) async {
    final response = await _dio.post(
      '/api/v1/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    final auth = AuthResponse.fromJson(response.data);
    setTokens(accessToken: auth.jwtToken, refreshToken: auth.refreshToken);
    return auth;
  }

  // ═══════════════════════════════════════════════════════════════
  //                       CHUNK ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// Upload a batch of raw chunks.
  Future<BatchUploadResponse> uploadRawChunks(
    List<Map<String, dynamic>> chunks,
  ) async {
    final response = await _dio.post(
      '/api/v1/chunks/raw/batch',
      data: {'chunks': chunks},
    );
    return BatchUploadResponse.fromJson(response.data);
  }

  /// Upload a batch of marked chunks.
  Future<BatchUploadResponse> uploadMarkedChunks(
    List<Map<String, dynamic>> chunks,
  ) async {
    final response = await _dio.post(
      '/api/v1/chunks/marked/batch',
      data: {'chunks': chunks},
    );
    return BatchUploadResponse.fromJson(response.data);
  }

  /// Get raw chunks for a user on a specific date.
  Future<List<Map<String, dynamic>>> getRawChunks(
    String userId,
    String date,
  ) async {
    final response = await _dio.get(
      '/api/v1/chunks/raw/$userId',
      queryParameters: {'date': date},
    );
    return List<Map<String, dynamic>>.from(response.data['chunks'] ?? []);
  }

  /// Get marked chunks for a user on a specific date.
  Future<List<Map<String, dynamic>>> getMarkedChunks(
    String userId,
    String date,
  ) async {
    final response = await _dio.get(
      '/api/v1/chunks/marked/$userId',
      queryParameters: {'date': date},
    );
    return List<Map<String, dynamic>>.from(response.data['chunks'] ?? []);
  }

  // ═══════════════════════════════════════════════════════════════
  //                       FRAUD ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// Trigger fraud analysis for a user's data.
  Future<FraudAnalysisResponse> triggerAnalysis(
    FraudAnalysisRequest request,
  ) async {
    final response = await _dio.post(
      '/api/v1/fraud/analyze',
      data: request.toJson(),
    );
    return FraudAnalysisResponse.fromJson(response.data);
  }

  /// Get fraud summary for a user on a specific date.
  Future<FraudSummaryResponse> getFraudSummary(
    String userId,
    String date,
  ) async {
    final response = await _dio.get(
      '/api/v1/fraud/summary/$userId',
      queryParameters: {'date': date},
    );
    return FraudSummaryResponse.fromJson(response.data);
  }

  /// Get fraud alerts for a user.
  Future<List<Map<String, dynamic>>> getFraudAlerts(String userId) async {
    final response = await _dio.get('/api/v1/fraud/alerts/$userId');
    return List<Map<String, dynamic>>.from(response.data['alerts'] ?? []);
  }

  // ═══════════════════════════════════════════════════════════════
  //                       REVIEW ENDPOINTS
  // ═══════════════════════════════════════════════════════════════

  /// Flag a chunk for manual review.
  Future<Map<String, dynamic>> flagForReview(
    FlagReviewRequest request,
  ) async {
    final response = await _dio.post(
      '/api/v1/review/flag',
      data: request.toJson(),
    );
    return Map<String, dynamic>.from(response.data);
  }
}
