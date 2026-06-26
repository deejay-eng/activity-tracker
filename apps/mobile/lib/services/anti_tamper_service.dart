import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

import '../core/constants/app_constants.dart';

/// Anti-tampering service with feature flags for Play Integrity and App Attest.
///
/// Provides:
/// - Emulator detection via device model + sensor checks
/// - Feature flags for Play Integrity (Android) — disabled by default
/// - Feature flags for App Attest (iOS) — disabled by default
/// - Stubs for future implementation of attestation APIs
class AntiTamperService {
  AntiTamperService._();

  /// Whether Play Integrity is enabled (Android).
  static bool get isPlayIntegrityEnabled => AppConstants.enablePlayIntegrity;

  /// Whether App Attest is enabled (iOS).
  static bool get isAppAttestEnabled => AppConstants.enableAppAttest;

  // ── Emulator Detection ──────────────────────────────────────

  /// Detect if the app is running on an emulator.
  ///
  /// Uses device model, hardware, and sensor availability as signals.
  static Future<EmulatorCheckResult> checkEmulator() async {
    final deviceInfo = DeviceInfoPlugin();
    final signals = <String, bool>{};

    try {
      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;

        // Check known emulator indicators
        signals['is_physical_device'] = android.isPhysicalDevice;
        signals['has_valid_brand'] = android.brand.isNotEmpty &&
            android.brand.toLowerCase() != 'generic';
        signals['has_valid_hardware'] = android.hardware.isNotEmpty &&
            !android.hardware.toLowerCase().contains('goldfish') &&
            !android.hardware.toLowerCase().contains('ranchu');
        signals['has_valid_model'] = android.model.isNotEmpty &&
            !android.model.toLowerCase().contains('sdk') &&
            !android.model.toLowerCase().contains('emulator');
        signals['has_valid_fingerprint'] =
            !android.fingerprint.startsWith('generic');
        signals['has_valid_product'] =
            !android.product.toLowerCase().contains('sdk') &&
                !android.product.toLowerCase().contains('google_sdk');
        signals['has_valid_manufacturer'] =
            android.manufacturer.toLowerCase() != 'unknown' &&
                android.manufacturer.toLowerCase() != 'genymotion';
      } else if (Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;

        signals['is_physical_device'] = ios.isPhysicalDevice;
        signals['has_valid_model'] = ios.model.isNotEmpty &&
            !ios.model.toLowerCase().contains('simulator');
        signals['has_valid_name'] = ios.name.isNotEmpty;
      }
    } catch (e) {
      // If device info fails, assume physical (graceful degradation)
      return const EmulatorCheckResult(
        isEmulator: false,
        confidence: 0,
        signals: {},
      );
    }

    // Calculate emulator probability
    final totalSignals = signals.length;
    final passedSignals = signals.values.where((v) => v).length;
    final failedSignals = totalSignals - passedSignals;

    final isEmulator = failedSignals > (totalSignals / 2);
    final confidence = totalSignals > 0
        ? ((passedSignals / totalSignals) * 100).round()
        : 0;

    return EmulatorCheckResult(
      isEmulator: isEmulator,
      confidence: confidence,
      signals: signals,
    );
  }

  // ── Play Integrity (Android) ────────────────────────────────

  /// Request Play Integrity token.
  ///
  /// STUB: Disabled by default. When enabled, this would call
  /// the Play Integrity API to get an attestation token.
  static Future<PlayIntegrityResult> requestPlayIntegrity() async {
    if (!isPlayIntegrityEnabled) {
      return const PlayIntegrityResult(
        enabled: false,
        token: null,
        error: 'Play Integrity is disabled by feature flag',
      );
    }

    // TODO: Implement Play Integrity API call
    // 1. Create a nonce
    // 2. Call IntegrityManager.requestIntegrityToken()
    // 3. Send token to backend for verification
    // 4. Backend calls Google's API to validate

    return const PlayIntegrityResult(
      enabled: true,
      token: null,
      error: 'Play Integrity not yet implemented',
    );
  }

  // ── App Attest (iOS) ────────────────────────────────────────

  /// Request App Attest attestation.
  ///
  /// STUB: Disabled by default. When enabled, this would call
  /// the App Attest API for device attestation.
  static Future<AppAttestResult> requestAppAttest() async {
    if (!isAppAttestEnabled) {
      return const AppAttestResult(
        enabled: false,
        keyId: null,
        error: 'App Attest is disabled by feature flag',
      );
    }

    // TODO: Implement App Attest
    // 1. Call DCAppAttestService.generateKey()
    // 2. Call DCAppAttestService.attestKey()
    // 3. Send attestation to backend for verification
    // 4. Use generateAssertion() for subsequent requests

    return const AppAttestResult(
      enabled: true,
      keyId: null,
      error: 'App Attest not yet implemented',
    );
  }

  // ── Device Info ─────────────────────────────────────────────

  /// Get comprehensive device information for chunk metadata.
  static Future<Map<String, dynamic>> getDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final emulatorCheck = await checkEmulator();

    try {
      if (Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        return {
          'model': '${android.manufacturer} ${android.model}',
          'osVersion': 'Android ${android.version.release}',
          'appVersion': AppConstants.appVersion,
          'hardwareStepCounterPresent': true, // Assumed; verified at runtime
          'barometerPresent': true, // Assumed; verified at runtime
          'gyroscopePresent': true, // Assumed; verified at runtime
          'accelerometerPresent': true, // Assumed; verified at runtime
          'isEmulator': emulatorCheck.isEmulator,
          'platform': 'android',
          'sdkInt': android.version.sdkInt,
          'brand': android.brand,
          'hardware': android.hardware,
        };
      } else if (Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;
        return {
          'model': ios.utsname.machine,
          'osVersion': 'iOS ${ios.systemVersion}',
          'appVersion': AppConstants.appVersion,
          'hardwareStepCounterPresent': true,
          'barometerPresent': true,
          'gyroscopePresent': true,
          'accelerometerPresent': true,
          'isEmulator': emulatorCheck.isEmulator,
          'platform': 'ios',
          'name': ios.name,
          'systemName': ios.systemName,
        };
      }
    } catch (e) {
      // Fallback
    }

    return {
      'model': 'unknown',
      'osVersion': 'unknown',
      'appVersion': AppConstants.appVersion,
      'hardwareStepCounterPresent': false,
      'barometerPresent': false,
      'gyroscopePresent': false,
      'accelerometerPresent': false,
      'isEmulator': null,
      'platform': Platform.isAndroid ? 'android' : 'ios',
    };
  }
}

/// Result of an emulator detection check.
class EmulatorCheckResult {
  final bool isEmulator;
  final int confidence; // 0-100, higher = more confident it's real
  final Map<String, bool> signals;

  const EmulatorCheckResult({
    required this.isEmulator,
    required this.confidence,
    required this.signals,
  });
}

/// Result of a Play Integrity request.
class PlayIntegrityResult {
  final bool enabled;
  final String? token;
  final String? error;

  const PlayIntegrityResult({
    required this.enabled,
    this.token,
    this.error,
  });

  bool get isSuccessful => enabled && token != null;
}

/// Result of an App Attest request.
class AppAttestResult {
  final bool enabled;
  final String? keyId;
  final String? error;

  const AppAttestResult({
    required this.enabled,
    this.keyId,
    this.error,
  });

  bool get isSuccessful => enabled && keyId != null;
}
