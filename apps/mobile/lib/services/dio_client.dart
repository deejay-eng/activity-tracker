import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_endpoints.dart';
import '../core/constants/app_constants.dart';

/// Configured Dio HTTP client with JWT auth and error handling interceptors.
class DioClient {
  DioClient._();

  /// Create a configured Dio instance.
  static Dio create(SharedPreferences prefs) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'X-App-Version': AppConstants.appVersion,
        },
      ),
    );

    // Add interceptors
    dio.interceptors.addAll([
      _AuthInterceptor(prefs: prefs, dio: dio),
      _ErrorInterceptor(),
      _RetryInterceptor(dio: dio),
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (obj) {}, // Suppress logs in production
      ),
    ]);

    return dio;
  }
}

/// JWT authentication interceptor.
///
/// Automatically adds Bearer token to requests and handles token refresh.
class _AuthInterceptor extends Interceptor {
  final SharedPreferences prefs;
  final Dio dio;
  bool _isRefreshing = false;

  _AuthInterceptor({required this.prefs, required this.dio});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = prefs.getString(AppConstants.keyAccessToken);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    // Add device ID header
    final deviceId = prefs.getString(AppConstants.keyDeviceId);
    if (deviceId != null) {
      options.headers['X-Device-ID'] = deviceId;
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;

      try {
        final refreshToken = prefs.getString(AppConstants.keyRefreshToken);
        if (refreshToken == null) {
          _isRefreshing = false;
          handler.next(err);
          return;
        }

        // Attempt token refresh
        final refreshDio = Dio(BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          headers: {'Content-Type': 'application/json'},
        ));

        final response = await refreshDio.post(
          ApiEndpoints.refreshToken,
          data: {'refresh_token': refreshToken},
        );

        if (response.statusCode == 200) {
          final newToken = response.data['access_token'] as String;
          await prefs.setString(AppConstants.keyAccessToken, newToken);

          if (response.data['refresh_token'] != null) {
            await prefs.setString(
                AppConstants.keyRefreshToken,
                response.data['refresh_token'] as String);
          }

          // Retry the original request with new token
          err.requestOptions.headers['Authorization'] =
              'Bearer $newToken';

          final retryResponse = await dio.fetch(err.requestOptions);
          _isRefreshing = false;
          handler.resolve(retryResponse);
          return;
        }
      } catch (e) {
        // Token refresh failed — user needs to re-authenticate
      }

      _isRefreshing = false;
    }

    handler.next(err);
  }
}

/// Error handling interceptor.
///
/// Transforms DioExceptions into user-friendly error messages.
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String message;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection timed out. Please check your connection.';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Request timed out while sending data.';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Response timed out. Server may be busy.';
        break;
      case DioExceptionType.connectionError:
        message = 'Unable to connect to server. Please try again.';
        break;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode ?? 0;
        if (statusCode >= 500) {
          message = 'Server error ($statusCode). Please try again later.';
        } else if (statusCode == 403) {
          message = 'Access denied.';
        } else if (statusCode == 404) {
          message = 'Resource not found.';
        } else if (statusCode == 429) {
          message = 'Too many requests. Please slow down.';
        } else {
          message = 'Request failed ($statusCode).';
        }
        break;
      default:
        message = 'An unexpected error occurred.';
    }

    handler.next(DioException(
      requestOptions: err.requestOptions,
      error: message,
      type: err.type,
      response: err.response,
    ));
  }
}

/// Retry interceptor with exponential backoff.
class _RetryInterceptor extends Interceptor {
  final Dio dio;
  static const int _maxRetries = 3;

  _RetryInterceptor({required this.dio});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final retryCount =
        err.requestOptions.extra['retryCount'] as int? ?? 0;

    // Only retry on network errors and 5xx responses
    final shouldRetry = retryCount < _maxRetries &&
        (err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.connectionError ||
            (err.response?.statusCode ?? 0) >= 500);

    if (shouldRetry) {
      final delay = Duration(
          milliseconds: 1000 * (1 << retryCount)); // Exponential backoff
      await Future.delayed(delay);

      err.requestOptions.extra['retryCount'] = retryCount + 1;

      try {
        final response = await dio.fetch(err.requestOptions);
        handler.resolve(response);
        return;
      } catch (e) {
        // Fall through to handler.next
      }
    }

    handler.next(err);
  }
}
