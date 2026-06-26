import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../data/datasources/health_datasource.dart';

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
    _motionGranted = await Permission.sensors.isGranted;
    _locationGranted = await Permission.location.isGranted;
    _notificationGranted = await Permission.notification.isGranted;
    setState(() {});
  }

  Future<void> _requestHealthPermission() async {
    final granted = await _healthDatasource.requestPermissions();
    setState(() => _healthGranted = granted);
  }

  Future<void> _requestPermission(Permission permission, Function(bool) updateState) async {
    final status = await permission.request();
    setState(() {
      updateState(status.isGranted);
    });
  }

  bool get _allRequiredGranted => _healthGranted && _motionGranted && _locationGranted;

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
              onTap: () => _requestPermission(Permission.sensors, (g) => _motionGranted = g),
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
                    ? () => context.go(AppRoutes.dashboard)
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
