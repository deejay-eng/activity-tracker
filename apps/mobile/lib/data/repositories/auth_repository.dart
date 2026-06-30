import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';

/// Repository for authentication operations.
///
/// Handles device registration, token management, and JWT storage.
class AuthRepository {
  final Dio dio;
  final SharedPreferences prefs;

  const AuthRepository({required this.dio, required this.prefs});

  /// Register a new device with the backend.
  ///
  /// Calls POST /api/v1/auth/register which returns a user_id and JWT pair.
  Future<UserModel?> registerDevice({
    required String deviceId,
    required String platform,
    required String osVersion,
    required String appVersion,
    String deviceModel = '',
  }) async {
    try {
      final response = await dio.post(
        ApiEndpoints.register,
        data: {
          'device_id': deviceId,
          'platform': platform,
          'os_version': osVersion,
          'app_version': appVersion,
          'device_model': deviceModel,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final user = UserModel.fromJson(response.data);
        await _storeTokens(user);
        return user;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('[AuthRepo] Registration failed: ${e.message}');
      return null;
    }
  }

  /// Refresh the access token using the refresh token.
  Future<bool> refreshToken() async {
    final refreshToken = prefs.getString(AppConstants.keyRefreshToken);
    if (refreshToken == null) return false;

    try {
      final response = await dio.post(
        ApiEndpoints.refreshToken,
        data: {'refresh_token': refreshToken},
      );

      if (response.statusCode == 200) {
        final newAccessToken = response.data['access_token'] as String;
        final newRefreshToken =
            response.data['refresh_token'] as String? ?? refreshToken;

        await prefs.setString(AppConstants.keyAccessToken, newAccessToken);
        await prefs.setString(AppConstants.keyRefreshToken, newRefreshToken);
        return true;
      }
      return false;
    } on DioException {
      return false;
    }
  }

  /// Get the current access token.
  String? get accessToken => prefs.getString(AppConstants.keyAccessToken);

  /// Get the current user ID.
  String? get userId => prefs.getString(AppConstants.keyUserId);

  /// Get the device ID.
  String? get deviceId => prefs.getString(AppConstants.keyDeviceId);

  /// Check if user is authenticated (has valid token).
  bool get isAuthenticated =>
      prefs.getString(AppConstants.keyAccessToken) != null;

  /// Logout — clear stored tokens.
  Future<void> logout() async {
    try {
      await dio.post(ApiEndpoints.logout);
    } catch (_) {
      // Best effort logout on server
    }

    await prefs.remove(AppConstants.keyAccessToken);
    await prefs.remove(AppConstants.keyRefreshToken);
    await prefs.remove(AppConstants.keyUserId);
  }

  /// Store tokens and user info in SharedPreferences.
  Future<void> _storeTokens(UserModel user) async {
    await prefs.setString(AppConstants.keyAccessToken, user.accessToken);
    await prefs.setString(AppConstants.keyRefreshToken, user.refreshToken);
    await prefs.setString(AppConstants.keyUserId, user.id);
    await prefs.setString(AppConstants.keyDeviceId, user.deviceId);
  }

  /// Store a device ID (generated on first launch).
  Future<void> storeDeviceId(String deviceId) async {
    await prefs.setString(AppConstants.keyDeviceId, deviceId);
  }
}
