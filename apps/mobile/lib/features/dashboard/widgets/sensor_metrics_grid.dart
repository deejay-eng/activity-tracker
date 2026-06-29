import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:pedometer/pedometer.dart';

import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/anti_tamper_service.dart';

class SensorMetricsGrid extends ConsumerStatefulWidget {
  const SensorMetricsGrid({super.key});

  @override
  ConsumerState<SensorMetricsGrid> createState() => _SensorMetricsGridState();
}

class _SensorMetricsGridState extends ConsumerState<SensorMetricsGrid> {
  final Battery _battery = Battery();
  int _batteryLevel = 100;
  BatteryState _batteryState = BatteryState.unknown;
  StreamSubscription<BatteryState>? _batterySubscription;

  // Live Pedometer fields
  int _pedometerSteps = 0;
  String _pedestrianStatus = 'unknown';
  StreamSubscription<StepCount>? _stepCountSubscription;
  StreamSubscription<PedestrianStatus>? _pedestrianSubscription;

  // Emulator check
  EmulatorCheckResult? _emulatorCheckResult;

  @override
  void initState() {
    super.initState();
    _initBattery();
    _initPedometer();
    _initEmulatorCheck();
  }

  Future<void> _initBattery() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      if (mounted) {
        setState(() {
          _batteryLevel = level;
          _batteryState = state;
        });
      }
      _batterySubscription = _battery.onBatteryStateChanged.listen((state) async {
        final level = await _battery.batteryLevel;
        if (mounted) {
          setState(() {
            _batteryLevel = level;
            _batteryState = state;
          });
        }
      });
    } catch (_) {}
  }

  void _initPedometer() {
    // Listen to hardware pedometer step counts
    _stepCountSubscription = Pedometer.stepCountStream.listen(
      (event) {
        if (mounted) {
          setState(() {
            _pedometerSteps = event.steps;
          });
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _pedometerSteps = -1; // -1 indicates unavailable
          });
        }
      },
    );

    // Listen to hardware pedestrian status (still/walking)
    _pedestrianSubscription = Pedometer.pedestrianStatusStream.listen(
      (event) {
        if (mounted) {
          setState(() {
            _pedestrianStatus = event.status;
          });
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _pedestrianStatus = 'unavailable';
          });
        }
      },
    );
  }

  Future<void> _initEmulatorCheck() async {
    try {
      final result = await AntiTamperService.checkEmulator();
      if (mounted) {
        setState(() {
          _emulatorCheckResult = result;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _batterySubscription?.cancel();
    _stepCountSubscription?.cancel();
    _pedestrianSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final heartRateAsync = ref.watch(dailyHeartRateProvider);
    final flightsAsync = ref.watch(dailyFlightsProvider);
    final totalCaloriesAsync = ref.watch(dailyTotalCaloriesProvider);
    final sleepAsync = ref.watch(dailySleepProvider);

    return Column(
      children: [
        // Category 1: Health Connect Metrics
        _buildExpansionCard(
          title: 'Health Connect / HealthKit',
          subtitle: 'Daily aggregated medical & activity parameters',
          icon: Icons.health_and_safety_rounded,
          iconColor: AppColors.primaryBlue,
          children: [
            // Heart Rate row
            _buildMetricRow(
              label: 'Daily Avg Heart Rate',
              value: heartRateAsync.when(
                loading: () => 'Loading...',
                error: (_, __) => 'Error',
                data: (hr) => hr > 0 ? '${hr.toStringAsFixed(0)} bpm' : '-- bpm',
              ),
              icon: Icons.favorite_rounded,
              iconColor: AppColors.riskRed,
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Flights Climbed row
            _buildMetricRow(
              label: 'Flights / Floors Climbed',
              value: flightsAsync.when(
                loading: () => 'Loading...',
                error: (_, __) => 'Error',
                data: (floors) => '$floors floors',
              ),
              icon: Icons.stairs_rounded,
              iconColor: AppColors.riskYellow,
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Total Calories Burned row
            _buildMetricRow(
              label: 'Total Energy Burned',
              value: totalCaloriesAsync.when(
                loading: () => 'Loading...',
                error: (_, __) => 'Error',
                data: (cal) => cal > 0 ? '${cal.toStringAsFixed(0)} kcal' : '-- kcal',
              ),
              icon: Icons.local_fire_department_rounded,
              iconColor: AppColors.riskOrange,
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Sleep duration row
            _buildMetricRow(
              label: 'Sleep Duration',
              value: sleepAsync.when(
                loading: () => 'Loading...',
                error: (_, __) => 'Error',
                data: (mins) {
                  if (mins == 0) return 'No sleep data';
                  final hours = mins ~/ 60;
                  final remainingMins = mins % 60;
                  return '${hours}h ${remainingMins}m';
                },
              ),
              icon: Icons.bedtime_rounded,
              iconColor: AppColors.accent,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Category 2: Live Motion & IMU Sensors
        _buildExpansionCard(
          title: 'Live Motion & IMU Sensors',
          subtitle: 'Real-time accelerometer, gyroscope, step detection',
          icon: Icons.motion_photos_on_rounded,
          iconColor: AppColors.primaryPurple,
          children: [
            // Accelerometer live stream
            StreamBuilder<AccelerometerEvent>(
              stream: accelerometerEventStream(
                samplingPeriod: const Duration(milliseconds: 200),
              ),
              builder: (context, snapshot) {
                final event = snapshot.data;
                final x = event?.x ?? 0.0;
                final y = event?.y ?? 0.0;
                final z = event?.z ?? 0.0;
                
                // Calculate correct magnitude and gravity difference
                final magnitude = math.sqrt(x * x + y * y + z * z);
                final gravityDiff = (magnitude - 9.81).abs();

                String inferredActivity = 'STILL';
                if (event != null) {
                  if (gravityDiff > 3.0) {
                    inferredActivity = 'RUNNING';
                  } else if (gravityDiff > 0.3) {
                    inferredActivity = 'WALKING';
                  }
                }

                return Column(
                  children: [
                    _buildMetricRow(
                      label: 'Accelerometer (X, Y, Z)',
                      value: event != null 
                          ? '${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)}, ${z.toStringAsFixed(2)} m/s²'
                          : 'Waiting for sensor...',
                      icon: Icons.sensors_rounded,
                      iconColor: AppColors.primaryBlue,
                    ),
                    const Divider(color: AppColors.surfaceLight, height: 1),
                    _buildMetricRow(
                      label: 'Inferred Activity State',
                      value: '$inferredActivity (Diff: ${gravityDiff.toStringAsFixed(2)})',
                      icon: inferredActivity == 'WALKING'
                          ? Icons.directions_walk_rounded
                          : inferredActivity == 'RUNNING'
                              ? Icons.directions_run_rounded
                              : Icons.accessibility_new_rounded,
                      iconColor: AppColors.primaryPurple,
                    ),
                  ],
                );
              },
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Gyroscope live stream
            StreamBuilder<GyroscopeEvent>(
              stream: gyroscopeEventStream(
                samplingPeriod: const Duration(milliseconds: 200),
              ),
              builder: (context, snapshot) {
                final event = snapshot.data;
                final x = event?.x ?? 0.0;
                final y = event?.y ?? 0.0;
                final z = event?.z ?? 0.0;

                return _buildMetricRow(
                  label: 'Gyroscope (X, Y, Z)',
                  value: event != null
                      ? '${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)}, ${z.toStringAsFixed(2)} rad/s'
                      : 'Waiting for sensor...',
                  icon: Icons.screen_rotation_rounded,
                  iconColor: AppColors.accent,
                );
              },
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Hardware step counter row
            _buildMetricRow(
              label: 'Pedometer Step Counter',
              value: _pedometerSteps >= 0 
                  ? '$_pedometerSteps steps (Boot)' 
                  : 'Sensor not available',
              icon: Icons.directions_run_rounded,
              iconColor: AppColors.success,
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Pedestrian Status row
            _buildMetricRow(
              label: 'Pedestrian Motion State',
              value: _pedestrianStatus.toUpperCase(),
              icon: Icons.nordic_walking_rounded,
              iconColor: AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Category 3: Live Environmental Sensors
        _buildExpansionCard(
          title: 'Live Environmental Sensors',
          subtitle: 'Magnetic field and barometric pressure data',
          icon: Icons.thermostat_rounded,
          iconColor: AppColors.accent,
          children: [
            // Magnetometer live stream
            StreamBuilder<MagnetometerEvent>(
              stream: magnetometerEventStream(
                samplingPeriod: const Duration(milliseconds: 200),
              ),
              builder: (context, snapshot) {
                final event = snapshot.data;
                final x = event?.x ?? 0.0;
                final y = event?.y ?? 0.0;
                final z = event?.z ?? 0.0;

                return _buildMetricRow(
                  label: 'Magnetometer (X, Y, Z)',
                  value: event != null
                      ? '${x.toStringAsFixed(1)}, ${y.toStringAsFixed(1)}, ${z.toStringAsFixed(1)} μT'
                      : 'Waiting for sensor...',
                  icon: Icons.explore_rounded,
                  iconColor: AppColors.riskYellow,
                );
              },
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Barometer / Pressure live stream
            StreamBuilder<BarometerEvent>(
              stream: barometerEventStream(
                samplingPeriod: const Duration(seconds: 1),
              ),
              builder: (context, snapshot) {
                final event = snapshot.data;
                final pressure = event?.pressure ?? 0.0;

                return _buildMetricRow(
                  label: 'Barometer / Pressure',
                  value: event != null
                      ? '${pressure.toStringAsFixed(1)} hPa'
                      : 'Sensor not present / active',
                  icon: Icons.compress_rounded,
                  iconColor: AppColors.primaryBlue,
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Category 4: GPS Location Updates
        _buildExpansionCard(
          title: 'GPS Location & Speed',
          subtitle: 'Real-time location, speed, and altitude displacement',
          icon: Icons.location_searching_rounded,
          iconColor: AppColors.success,
          children: [
            // Geolocator stream
            StreamBuilder<Position>(
              stream: Geolocator.getPositionStream(
                locationSettings: const LocationSettings(
                  accuracy: LocationAccuracy.high,
                  distanceFilter: 1,
                ),
              ),
              builder: (context, snapshot) {
                final pos = snapshot.data;
                final lat = pos?.latitude ?? 0.0;
                final lng = pos?.longitude ?? 0.0;
                final alt = pos?.altitude ?? 0.0;
                final speedKmh = (pos?.speed ?? 0.0) * 3.6;

                return Column(
                  children: [
                    _buildMetricRow(
                      label: 'Coordinates (Lat, Lng)',
                      value: pos != null
                          ? '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}'
                          : 'Acquiring GPS fix...',
                      icon: Icons.my_location_rounded,
                      iconColor: AppColors.accent,
                    ),
                    const Divider(color: AppColors.surfaceLight, height: 1),
                    _buildMetricRow(
                      label: 'GPS Speed & Altitude',
                      value: pos != null
                          ? '${speedKmh.toStringAsFixed(1)} km/h • Alt: ${alt.toStringAsFixed(1)}m'
                          : 'Waiting for speed...',
                      icon: Icons.speed_rounded,
                      iconColor: AppColors.accent,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Category 5: System & Security Integrity
        _buildExpansionCard(
          title: 'System & Security Integrity',
          subtitle: 'Device checking, play integrity, and anti-tamper',
          icon: Icons.security_rounded,
          iconColor: AppColors.riskRed,
          children: [
            // Physical Device check row
            _buildMetricRow(
              label: 'Device Environment',
              value: _emulatorCheckResult != null
                  ? (_emulatorCheckResult!.isEmulator ? 'Emulator/Simulator (Alert)' : 'Physical Device')
                  : 'Checking...',
              icon: Icons.smartphone_rounded,
              iconColor: _emulatorCheckResult != null && _emulatorCheckResult!.isEmulator 
                  ? AppColors.riskRed 
                  : AppColors.success,
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Play Integrity / App Attest row
            _buildMetricRow(
              label: Platform.isAndroid ? 'Play Integrity (Android)' : 'App Attest (iOS)',
              value: Platform.isAndroid
                  ? (AntiTamperService.isPlayIntegrityEnabled ? 'Enabled' : 'Disabled by feature flag')
                  : (AntiTamperService.isAppAttestEnabled ? 'Enabled' : 'Disabled by feature flag'),
              icon: Icons.verified_user_rounded,
              iconColor: AppColors.primaryPurple,
            ),
            const Divider(color: AppColors.surfaceLight, height: 1),
            // Battery Level row
            _buildMetricRow(
              label: 'Battery & Charger Status',
              value: '$_batteryLevel% • ${_batteryStateString(_batteryState)}',
              icon: _batteryIcon(_batteryState),
              iconColor: AppColors.riskYellow,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpansionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceLight, width: 1.0),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
        ),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          iconColor: AppColors.textSecondary,
          collapsedIconColor: AppColors.textTertiary,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(children: children),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _batteryStateString(BatteryState state) {
    switch (state) {
      case BatteryState.charging:
        return 'Charging';
      case BatteryState.discharging:
        return 'Discharging';
      case BatteryState.full:
        return 'Full';
      default:
        return 'Unknown';
    }
  }

  IconData _batteryIcon(BatteryState state) {
    if (state == BatteryState.charging) {
      return Icons.battery_charging_full_rounded;
    }
    return Icons.battery_std_rounded;
  }
}
