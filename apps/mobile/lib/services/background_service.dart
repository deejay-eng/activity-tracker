import 'dart:async';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';

import '../data/datasources/health_datasource.dart';
import '../data/datasources/sensor_datasource.dart';
import '../data/datasources/location_datasource.dart';
import '../data/datasources/pedometer_datasource.dart';
import '../data/datasources/activity_datasource.dart';
import 'chunk_builder_service.dart';

/// Manages the background service for continuous data collection.
///
/// Uses flutter_background_service to run a foreground service that:
/// - Collects health data every 15 minutes
/// - Samples sensors continuously (50Hz)
/// - Tracks GPS every 10 seconds
/// - Builds 5-minute chunks
class BackgroundServiceManager {
  BackgroundServiceManager._();

  /// Initialize the background service.
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: true,
        isForegroundMode: true,
        autoStartOnBoot: true,
        foregroundServiceNotificationId: 888,
        initialNotificationTitle: 'Fake Step Detector',
        initialNotificationContent: 'Monitoring step activity...',
        foregroundServiceTypes: [AndroidForegroundType.health],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: _onStart,
        onBackground: _onIosBackground,
      ),
    );
  }

  /// iOS background handler.
  @pragma('vm:entry-point')
  static Future<bool> _onIosBackground(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  /// Main background service entry point.
  @pragma('vm:entry-point')
  static Future<void> _onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    // Initialize data sources
    final healthDatasource = HealthDatasource();
    final sensorDatasource = SensorDatasource();
    final locationDatasource = LocationDatasource();
    final pedometerDatasource = PedometerDatasource();
    final activityDatasource = ActivityDatasource();
    final chunkBuilder = ChunkBuilderService();

    // Start continuous sensor collection
    sensorDatasource.startListening();
    pedometerDatasource.startListening();
    locationDatasource.startTracking();
    activityDatasource.startTracking();

    // Track last health fetch
    DateTime lastHealthFetch = DateTime.now();

    // ── 5-Minute Chunk Builder Timer ──────────────────────
    Timer.periodic(const Duration(minutes: 5), (timer) async {
      try {
        // Flush sensor data
        final sensorData = sensorDatasource.flushBuffers();
        final gpsData = locationDatasource.flushBuffer();
        final pedometerData = pedometerDatasource.flushData();
        final activityData = activityDatasource.flushBuffer();

        // Fetch health data if interval has passed
        Map<String, dynamic>? healthData;
        final now = DateTime.now();
        if (now.difference(lastHealthFetch).inMinutes >= 15) {
          final chunkEnd = now;
          final chunkStart = chunkEnd.subtract(const Duration(minutes: 5));
          healthData = await healthDatasource.readChunkHealthData(
            chunkStart: chunkStart,
            chunkEnd: chunkEnd,
          );
          lastHealthFetch = now;
        }

        // Build chunk
        await chunkBuilder.buildAndSaveChunk(
          healthData: healthData,
          sensorData: {
            ...sensorData,
            'stepCounterValue': pedometerData['stepCounterValue'],
            'stepDetectorCount': pedometerData['stepDetectorCount'],
          },
          gpsData: gpsData,
          activityData: activityData,
        );

        // Update notification
        if (service is AndroidServiceInstance) {
          service.setForegroundNotificationInfo(
            title: 'Fake Step Detector',
            content: 'Last chunk: ${now.hour}:${now.minute.toString().padLeft(2, '0')} · Active',
          );
        }
      } catch (e) {
        // Log error but don't crash the service
      }
    });

    // ── Service Control Listener ─────────────────────────
    service.on('stopService').listen((event) {
      sensorDatasource.dispose();
      locationDatasource.dispose();
      pedometerDatasource.dispose();
      activityDatasource.dispose();
      service.stopSelf();
    });

    // Send status updates
    Timer.periodic(const Duration(seconds: 30), (timer) {
      service.invoke('update', {
        'isRunning': true,
        'timestamp': DateTime.now().toIso8601String(),
        'sensorBuffers': sensorDatasource.bufferSizes,
        'gpsPoints': locationDatasource.bufferSize,
      });
    });
  }

  /// Start the background service.
  static Future<void> start() async {
    final service = FlutterBackgroundService();
    await service.startService();
  }

  /// Stop the background service.
  static Future<void> stop() async {
    final service = FlutterBackgroundService();
    service.invoke('stopService');
  }

  /// Check if the service is running.
  static Future<bool> isRunning() async {
    final service = FlutterBackgroundService();
    return await service.isRunning();
  }
}
