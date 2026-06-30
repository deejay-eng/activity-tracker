import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/risk_ring_widget.dart';
import 'widgets/step_counter_widget.dart';
import 'widgets/sensor_metrics_grid.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepCountAsync = ref.watch(dailyStepCountProvider);
    final distanceAsync = ref.watch(dailyDistanceProvider);
    final caloriesAsync = ref.watch(dailyTotalCaloriesProvider);
    final riskSummaryAsync = ref.watch(dailyRiskSummaryProvider);
    final heartRateAsync = ref.watch(dailyHeartRateProvider);
    final flightsAsync = ref.watch(dailyFlightsProvider);
    final sleepAsync = ref.watch(dailySleepProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryBlue,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            // Invalidate the sync provider to re-fetch from Health Connect
            ref.invalidate(healthSyncProvider);
            ref.invalidate(dailyStepCountProvider);
            ref.invalidate(dailyDistanceProvider);
            ref.invalidate(dailyCaloriesProvider);
            ref.invalidate(dailyTotalCaloriesProvider);
            ref.invalidate(dailyHeartRateProvider);
            ref.invalidate(dailyFlightsProvider);
            ref.invalidate(dailySleepProvider);
            ref.invalidate(dailyRiskSummaryProvider);
            ref.invalidate(dailyRawChunksProvider);
            // Wait for the sync to complete
            await ref.read(healthSyncProvider.future);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 40),
                stepCountAsync.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: AppColors.primaryBlue),
                          SizedBox(height: 16),
                          Text(
                            'Syncing Health Connect data...',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  error: (err, __) => Center(
                    child: StepCounterWidget(
                      stepCount: 0, distance: 0, calories: 0,
                      heartRate: 0, flights: 0, sleepMinutes: 0,
                    ),
                  ),
                  data: (steps) {
                    final distance = distanceAsync.value ?? 0.0;
                    final calories = caloriesAsync.value ?? 0.0;
                    final heartRate = heartRateAsync.value ?? 0.0;
                    final flights = flightsAsync.value ?? 0;
                    final sleepMinutes = sleepAsync.value ?? 0;
                    return Center(
                      child: StepCounterWidget(
                        stepCount: steps,
                        distance: distance,
                        calories: calories,
                        heartRate: heartRate,
                        flights: flights,
                        sleepMinutes: sleepMinutes,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 48),
                riskSummaryAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryBlue)),
                  error: (_, __) => const Center(
                    child: RiskRingWidget(
                      greenCount: 0, yellowCount: 0, orangeCount: 0, redCount: 0,
                    ),
                  ),
                  data: (summary) => Center(
                    child: RiskRingWidget(
                      greenCount: summary['green'] ?? 0,
                      yellowCount: summary['yellow'] ?? 0,
                      orangeCount: summary['orange'] ?? 0,
                      redCount: summary['red'] ?? 0,
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                const Text(
                  'SENSORS & ACTIVITY PARAMETERS',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                const SensorMetricsGrid(),
                const SizedBox(height: 48),
                const Text(
                  'EXPLORE DATA',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        title: 'All Chunks',
                        subtitle: 'View today\'s chunks',
                        icon: Icons.grid_view_rounded,
                        color: AppColors.primaryBlue,
                        onTap: () => context.push(AppRoutes.chunks),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _QuickActionCard(
                        title: 'Fraud Log',
                        subtitle: 'Review flagged entries',
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.riskOrange,
                        onTap: () => context.push(AppRoutes.fraudLog),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Fake Step Detector',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Engine Active • Syncing',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.admin_panel_settings, color: AppColors.textSecondary),
              onPressed: () => context.push(AppRoutes.admin),
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: AppColors.textSecondary),
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
