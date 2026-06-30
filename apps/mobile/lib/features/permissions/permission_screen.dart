import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/health_datasource.dart';
import '../../services/background_service.dart';

class PermissionScreen extends ConsumerStatefulWidget {
  const PermissionScreen({super.key});

  @override
  ConsumerState<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends ConsumerState<PermissionScreen> {
  final HealthDatasource _healthDatasource = HealthDatasource();
  bool _healthGranted = false;
  bool _motionGranted = false;
  bool _locationGranted = false;
  bool _notificationGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    _healthGranted = await _healthDatasource.hasPermissions();
    _motionGranted = await Permission.activityRecognition.isGranted;
    _locationGranted = await Permission.location.isGranted;
    _notificationGranted = await Permission.notification.isGranted;
    setState(() {});
  }

  Future<void> _requestHealthPermission() async {
    if (!mounted) return;

    final available = await _healthDatasource.isHealthConnectAvailable();
    if (!available) {
      final install = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Install Health Connect',
              style: TextStyle(color: AppColors.textPrimary)),
          content: const Text(
            'Health Connect is required to read step and health data. '
            'Would you like to install it from the Play Store?',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Install'),
            ),
          ],
        ),
      );
      if (install == true) {
        await _healthDatasource.installHealthConnect();
      }
      return;
    }

    // Health Connect is installed — request permissions
    final granted = await _healthDatasource.requestPermissions();

    if (!granted) {
      if (!mounted) return;
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Grant Health Connect Permissions',
              style: TextStyle(color: AppColors.textPrimary)),
          content: const Text(
            'The permission request did not complete. Please open the '
            'Health Connect app, go to "App permissions", find '
            '"Fake Step Detector", and grant all requested permissions. '
            'Then tap "Try Again" below.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('skip'),
              child: const Text('Skip'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('retry'),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
      if (action == 'retry') {
        final nowGranted = await _healthDatasource.hasPermissions();
        if (mounted) {
          setState(() => _healthGranted = nowGranted);
          if (!nowGranted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Permissions still not detected. Make sure you granted '
                  'all requested permissions in Health Connect for '
                  'Fake Step Detector.',
                ),
              ),
            );
          }
        }
      }
      return;
    }

    if (mounted) setState(() => _healthGranted = true);
  }

  Future<void> _requestPermission(Permission permission, Function(bool) updateState) async {
    final status = await permission.request();
    setState(() {
      updateState(status.isGranted);
    });
  }

  bool get _allRequiredGranted => _healthGranted && _motionGranted && _locationGranted;

  Future<void> _syncAndNavigate(BuildContext context, WidgetRef ref) async {
    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          color: AppColors.surface,
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppColors.primaryBlue),
                SizedBox(height: 20),
                Text(
                  'Registering & Syncing...',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Setting up your device and pulling data',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Auto-register device
      final authRepo = ref.read(authRepositoryProvider);
      
      if (!authRepo.isAuthenticated) {
        final deviceInfo = DeviceInfoPlugin();
        String osVersion = '';
        String model = '';
        String platformStr = Platform.isAndroid ? 'android' : 'ios';
        
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          osVersion = androidInfo.version.release;
          model = androidInfo.model;
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          osVersion = iosInfo.systemVersion;
          model = iosInfo.utsname.machine;
        }

        String deviceId = authRepo.deviceId ?? const Uuid().v4();
        await authRepo.storeDeviceId(deviceId);

        final user = await authRepo.registerDevice(
          deviceId: deviceId,
          platform: platformStr,
          osVersion: osVersion,
          appVersion: AppConstants.appVersion,
          deviceModel: model,
        );
        
        if (user != null) {
          debugPrint('[PermissionScreen] Auto-registration successful: ${user.id}');
        } else {
          debugPrint('[PermissionScreen] Auto-registration failed, will retry later.');
        }
      }

      // Trigger the initial sync
      final chunkBuilder = ref.read(chunkBuilderServiceProvider);
      final healthDs = ref.read(healthDatasourceProvider);
      final now = DateTime.now();
      final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await chunkBuilder.fillHistoricalChunks(
        date: dateStr,
        healthDatasource: healthDs,
      );
    } catch (_) {
      // Non-fatal — dashboard will retry
    }

    // Start background service since permissions are now granted
    await BackgroundServiceManager.start();

    if (!mounted) return;
    Navigator.of(context).pop(); // Dismiss loading dialog
    context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Required Permissions'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'We need access to the following data sources to build an accurate fraud model.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),
            _PermissionCard(
              title: 'Health Connect',
              description: 'Access step counts and health data',
              icon: Icons.health_and_safety,
              isGranted: _healthGranted,
              onTap: _requestHealthPermission,
            ),
            const SizedBox(height: 16),
            _PermissionCard(
              title: 'Motion & Fitness',
              description: 'Access raw accelerometer and gyroscope',
              icon: Icons.directions_run,
              isGranted: _motionGranted,
              onTap: () => _requestPermission(Permission.activityRecognition, (g) => _motionGranted = g),
            ),
            const SizedBox(height: 16),
            _PermissionCard(
              title: 'Location',
              description: 'Detect vehicle travel anomalies',
              icon: Icons.location_on,
              isGranted: _locationGranted,
              onTap: () => _requestPermission(Permission.locationWhenInUse, (g) => _locationGranted = g),
            ),
            const SizedBox(height: 16),
            _PermissionCard(
              title: 'Notifications',
              description: 'Alerts for high-risk fraud (Optional)',
              icon: Icons.notifications,
              isGranted: _notificationGranted,
              onTap: () => _requestPermission(Permission.notification, (g) => _notificationGranted = g),
              isOptional: true,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _allRequiredGranted
                    ? () => _syncAndNavigate(context, ref)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  disabledBackgroundColor: AppColors.surfaceLight,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Continue to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isGranted;
  final VoidCallback onTap;
  final bool isOptional;

  const _PermissionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.isGranted,
    required this.onTap,
    this.isOptional = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isGranted ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isGranted ? AppColors.success.withOpacity(0.5) : AppColors.surfaceLight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isGranted ? AppColors.success.withOpacity(0.2) : AppColors.surfaceLight.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isGranted ? AppColors.success : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (isOptional)
                        const Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Text(
                            '(Optional)',
                            style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (isGranted)
              const Icon(Icons.check_circle, color: AppColors.success)
            else
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
