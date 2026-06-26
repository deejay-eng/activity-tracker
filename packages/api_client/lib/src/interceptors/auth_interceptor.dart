import 'package:dio/dio.dart';

/// JWT authentication interceptor for Dio.
///
/// Automatically adds the Authorization header with the JWT token
/// to all outgoing requests, and handles 401 responses by refreshing
/// the token.
class AuthInterceptor extends Interceptor {
  String? _accessToken;
  String? _refreshToken;
  final Future<Map<String, String>> Function(String refreshToken)? onRefresh;

  AuthInterceptor({this.onRefresh});

  /// Set the current tokens.
  void setTokens({required String accessToken, required String refreshToken}) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  /// Clear stored tokens.
  void clearTokens() {
    _accessToken = null;
    _refreshToken = null;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_accessToken != null) {
      options.headers['Authorization'] = 'Bearer $_accessToken';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 &&
        _refreshToken != null &&
        onRefresh != null) {
      try {
        final tokens = await onRefresh!(_refreshToken!);
        _accessToken = tokens['access_token'];
        _refreshToken = tokens['refresh_token'];

        // Retry the original request with new token
        final options = err.requestOptions;
        options.headers['Authorization'] = 'Bearer $_accessToken';

        final response = await Dio().fetch(options);
        handler.resolve(response);
        return;
      } catch (_) {
        // Refresh failed, propagate original error
      }
    }
    handler.next(err);
  }
}
