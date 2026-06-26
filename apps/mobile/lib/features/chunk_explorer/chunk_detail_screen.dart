import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Chunk ${widget.chunkId}'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_showRaw) ...[
              _buildRiskHeader(),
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
              _buildFlagCard(
                'C_01_ZERO_DIST_HIGH_STEPS',
                'Hardware step counter increasing but GPS shows zero distance moved.',
                AppColors.riskRed,
              ),
              const SizedBox(height: 16),
              _buildFlagCard(
                'S_02_WASHING_MACHINE',
                'Strong 13Hz peak in accelerometer data indicative of washing machine vibration.',
                AppColors.riskRed,
              ),
            ] else ...[
              const Text(
                'RAW SENSOR DATA',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              _buildRawDataCard('Health', 'Steps: 1240\nDistance: 0m\nHR: None'),
              const SizedBox(height: 16),
              _buildRawDataCard('Sensors', 'Accel Samples: 15000\nGyro Samples: 15000\nHardware Step Diff: 0'),
              const SizedBox(height: 16),
              _buildRawDataCard('GPS', 'Points: 12\nAvg Speed: 0.0 m/s'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRiskHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.riskRedLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.riskRed.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Composite Score',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
              ),
              SizedBox(height: 4),
              Text(
                'Critical Risk',
                style: TextStyle(color: AppColors.riskRed, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text(
            '92',
            style: const TextStyle(
              color: AppColors.riskRed,
              fontSize: 48,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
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
              Text(
                code,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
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
            ),
          ),
        ],
      ),
    );
  }
}
