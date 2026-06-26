import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_colors.dart';

class ChunkDetailScreen extends ConsumerStatefulWidget {
  final String chunkId;

  const ChunkDetailScreen({super.key, required this.chunkId});

  @override
  ConsumerState<ChunkDetailScreen> createState() => _ChunkDetailScreenState();
}

class _ChunkDetailScreenState extends ConsumerState<ChunkDetailScreen> {
  bool _showRaw = false;

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(chunkDetailProvider(widget.chunkId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Chunk Detail'),
        actions: [
          Row(
            children: [
              const Text('Raw', style: TextStyle(color: AppColors.textSecondary)),
              Switch(
                value: _showRaw,
                onChanged: (val) => setState(() => _showRaw = val),
                activeColor: AppColors.primaryBlue,
              ),
            ],
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
        error: (err, _) => Center(
          child: Text(
            'Error: $err',
            style: const TextStyle(color: AppColors.riskRed),
          ),
        ),
        data: (detail) {
          if (detail == null) {
            return const Center(
              child: Text(
                'Chunk not found',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          final raw = detail['raw'] as Map<String, dynamic>;
          final marked = detail['marked'] as Map<String, dynamic>?;

          if (!_showRaw) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRiskHeader(marked),
                  const SizedBox(height: 32),
                  const Text(
                    'TRIGGERED FLAGS',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildFlagsSection(marked),
                ],
              ),
            );
          } else {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'RAW TELEMETRY DATA',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildRawSection(raw),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildRiskHeader(Map<String, dynamic>? marked) {
    final score = marked?['composite_score'] as int? ?? 0;
    final riskLabel = marked?['risk_label'] as String? ?? 'green';

    Color color;
    String riskTitle;
    Color bgColor;

    switch (riskLabel) {
      case 'red':
        color = AppColors.riskRed;
        riskTitle = 'Critical Risk';
        bgColor = AppColors.riskRed.withOpacity(0.15);
        break;
      case 'orange':
        color = AppColors.riskOrange;
        riskTitle = 'High Risk';
        bgColor = AppColors.riskOrange.withOpacity(0.15);
        break;
      case 'yellow':
        color = AppColors.riskYellow;
        riskTitle = 'Moderate Risk';
        bgColor = AppColors.riskYellow.withOpacity(0.15);
        break;
      default:
        color = AppColors.riskGreen;
        riskTitle = marked != null ? 'Low Risk' : 'Not Analyzed';
        bgColor = AppColors.riskGreen.withOpacity(0.15);
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Composite Score',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                riskTitle,
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text(
            marked != null ? '$score' : '--',
            style: TextStyle(
              color: color,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlagsSection(Map<String, dynamic>? marked) {
    if (marked == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'This chunk has not been analyzed by the backend yet.\nTriggered flags will appear here once analysis is complete.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final flags = marked['flags'] as Map<String, dynamic>? ?? {};
    final triggeredFlags = flags.entries.where((e) {
      if (e.value is bool) return e.value as bool;
      if (e.value is num) return (e.value as num) > 0;
      return false;
    }).toList();

    if (triggeredFlags.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: const Column(
          children: [
            Icon(Icons.verified_user_outlined, color: AppColors.success, size: 40),
            SizedBox(height: 16),
            Text(
              'No Flags Triggered',
              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'This chunk cleared all fraud checks successfully.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final riskLabel = marked['risk_label'] as String? ?? 'yellow';
    Color color;
    switch (riskLabel) {
      case 'red':
        color = AppColors.riskRed;
        break;
      case 'orange':
        color = AppColors.riskOrange;
        break;
      default:
        color = AppColors.riskYellow;
    }

    return Column(
      children: triggeredFlags.map((e) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildFlagCard(
            e.key,
            _getFlagDescription(e.key),
            color,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFlagCard(String code, String desc, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  code,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildRawSection(Map<String, dynamic> raw) {
    final health = raw['health_data'] as Map<String, dynamic>? ?? {};
    final sensors = raw['sensor_data'] as Map<String, dynamic>? ?? {};
    final gps = raw['gps_data'] as Map<String, dynamic>? ?? {};
    final device = raw['device_info'] as Map<String, dynamic>? ?? {};

    final healthStr = 'Steps: ${health['totalSteps'] ?? 0}\n'
        'Distance: ${(health['totalDistanceMeters'] as num?)?.toStringAsFixed(1) ?? '0.0'} m\n'
        'HR (Avg/Min/Max): ${health['avgHeartRate']?.toStringAsFixed(1) ?? '--'} / ${health['minHeartRate']?.toStringAsFixed(1) ?? '--'} / ${health['maxHeartRate']?.toStringAsFixed(1) ?? '--'} bpm\n'
        'Calories: ${(health['activeCalories'] as num?)?.toStringAsFixed(1) ?? '0.0'} kcal';

    final sensorsStr = 'Accel Samples: ${sensors['accelerometer_samples'] ?? 0}\n'
        'Gyro Samples: ${sensors['gyroscope_samples'] ?? 0}\n'
        'Step Counter Diff: ${sensors['step_counter_diff'] ?? 0}';

    final gpsStr = 'Points: ${gps['points_count'] ?? 0}\n'
        'Avg Speed: ${(gps['avg_speed'] as num?)?.toStringAsFixed(2) ?? '0.00'} m/s\n'
        'Total Distance: ${(gps['total_distance'] as num?)?.toStringAsFixed(1) ?? '0.0'} m';

    final deviceStr = 'Model: ${device['device_model'] ?? 'Unknown'}\n'
        'Platform: ${device['platform'] ?? 'Unknown'}\n'
        'OS Version: ${device['os_version'] ?? 'Unknown'}';

    return Column(
      children: [
        _buildRawDataCard('Health Metrics', healthStr),
        const SizedBox(height: 16),
        _buildRawDataCard('Sensor Metrics', sensorsStr),
        const SizedBox(height: 16),
        _buildRawDataCard('GPS Metrics', gpsStr),
        const SizedBox(height: 16),
        _buildRawDataCard('Device Info', deviceStr),
      ],
    );
  }

  Widget _buildRawDataCard(String title, String data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  String _getFlagDescription(String code) {
    switch (code) {
      case 'C_01_ZERO_DIST_HIGH_STEPS':
        return 'Hardware steps increased significantly while GPS remained static.';
      case 'S_02_WASHING_MACHINE':
        return 'Strong periodic spectrum matching mechanical washing machine frequencies.';
      case 'T_01_NIGHT_WALKER':
        return 'Substantial step activity detected during unusual nocturnal hours.';
      case 'P_01_CADENCE_LIMIT':
        return 'Physical cadence exceeds normal human limits (> 250 steps/min).';
      default:
        return 'Flagged by rule: $code';
    }
  }
}
