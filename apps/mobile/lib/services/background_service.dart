import 'dart:async';
import 'dart:ui';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database/app_database.dart';
import '../data/repositories/chunk_repository.dart';
import '../data/repositories/sync_repository.dart';
import '../data/datasources/health_datasource.dart';
import '../data/datasources/sensor_datasource.dart';
import '../data/datasources/location_datasource.dart';
import '../data/datasources/pedometer_datasource.dart';
import '../data/datasources/activity_datasource.dart';
import 'chunk_builder_service.dart';
import 'dio_client.dart';

/// Manages the background service for continuous data collection.
///
/// Uses flutter_background_service to run a foreground service that:
/// - Collects health data every 15 minutes
/// - Samples sensors continuously (50Hz)
/// - Tracks GPS every 10 seconds
/// - Builds 5-minute chunks
@pragma('vm:entry-point')
class BackgroundServiceManager {
  BackgroundServiceManager._();

  /// Initialize the background service.
  @pragma('vm:entry-point')
  static Future<void> initialize() async {
    final service = FlutterBackgroundService();

    final healthDatasource = HealthDatasource();
    final locationDatasource = LocationDatasource();
    
    bool hasHealth = false;
    bool hasLocation = false;
    try {
      hasHealth = await healthDatasource.hasPermissions();
      hasLocation = await locationDatasource.hasPermissions();
    } catch (_) {
      // Ignore
    }
    
    final shouldAutoStart = hasHealth && hasLocation;

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onStart,
        autoStart: shouldAutoStart,
        isForegroundMode: true,
        autoStartOnBoot: true,
        foregroundServiceNotificationId: 888,
        initialNotificationTitle: 'Fake Step Detector',
        initialNotificationContent: 'Monitoring step activity...',
        foregroundServiceTypes: [AndroidForegroundType.health],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: shouldAutoStart,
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

    // Initialize database, repositories, and preferences
    final database = AppDatabase();
    final chunkRepository = ChunkRepository(database: database);
    final sharedPrefs = await SharedPreferences.getInstance();
    final userId = sharedPrefs.getString('user_id') ?? 'local_user';
    final dio = DioClient.create(sharedPrefs);
    final syncRepository = SyncRepository(database: database, dio: dio);

    // Initialize data sources
    final healthDatasource = HealthDatasource();
    final sensorDatasource = SensorDatasource();
    final locationDatasource = LocationDatasource();
    final pedometerDatasource = PedometerDatasource();
    final activityDatasource = ActivityDatasource();
    
    final chunkBuilder = ChunkBuilderService();
    chunkBuilder.initialize(
      chunkRepository: chunkRepository,
      userId: userId,
      timezone: DateTime.now().timeZoneName,
    );

    // Start continuous sensor collection
    sensorDatasource.startListening();
    pedometerDatasource.startListening();
    locationDatasource.startTracking();
    activityDatasource.startTracking();

    // ── 5-Minute Chunk Builder Timer ──────────────────────
    Timer.periodic(const Duration(minutes: 5), (timer) async {
      try {
        // Flush sensor data
        final sensorData = sensorDatasource.flushBuffers();
        final gpsData = locationDatasource.flushBuffer();
        final pedometerData = pedometerDatasource.flushData();
        final activityData = activityDatasource.flushBuffer();

        // Fetch health data for the matching 5-minute interval
        final now = DateTime.now();
        final chunkEnd = now;
        final chunkStart = chunkEnd.subtract(const Duration(minutes: 5));
        final healthData = await healthDatasource.readChunkHealthData(
          chunkStart: chunkStart,
          chunkEnd: chunkEnd,
        );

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

        // Process sync queue to upload the chunk immediately!
        await syncRepository.processSyncQueue();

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
