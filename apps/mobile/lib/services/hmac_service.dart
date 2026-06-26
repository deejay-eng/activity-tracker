import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';

/// HMAC signing service for tamper detection.
///
/// Signs payloads with a device-specific secret key using HMAC-SHA256.
/// The secret is generated once per device and stored securely.
class HmacService {
  HmacService._();

  static String? _cachedSecret;

  /// Sign a payload string with HMAC-SHA256.
  static String sign(String payload) {
    final secret = _cachedSecret ?? _defaultSecret;
    final key = utf8.encode(secret);
    final bytes = utf8.encode(payload);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(bytes);
    return digest.toString();
  }

  /// Verify a signature matches the expected HMAC.
  static bool verify(String payload, String signature) {
    final computed = sign(payload);
    return computed == signature;
  }

  /// Initialize the HMAC service with a device-specific secret.
  ///
  /// Generates a new secret on first run and persists it.
  static Future<void> initialize(SharedPreferences prefs) async {
    _cachedSecret = prefs.getString(AppConstants.keyHmacSecret);

    if (_cachedSecret == null) {
      _cachedSecret = _generateSecret();
      await prefs.setString(AppConstants.keyHmacSecret, _cachedSecret!);
    }
  }

  /// Generate a random HMAC secret.
  static String _generateSecret() {
    final uuid = const Uuid().v4();
    final timestamp = DateTime.now().microsecondsSinceEpoch.toString();
    final seed = '$uuid-$timestamp';
    final bytes = utf8.encode(seed);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Default secret for testing (overridden by device-specific secret).
  static const String _defaultSecret =
      'fsd_default_hmac_secret_change_in_production';

  /// Get the current secret (for testing/debugging).
  static String? get currentSecret => _cachedSecret;

  /// Sign a JSON payload.
  static String signJson(Map<String, dynamic> json) {
    final payload = jsonEncode(json);
    return sign(payload);
  }

  /// Create a signed envelope containing the payload and its signature.
  static Map<String, dynamic> createSignedPayload(
      Map<String, dynamic> data) {
    final payload = jsonEncode(data);
    final signature = sign(payload);
    return {
      'payload': data,
      'signature': signature,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
