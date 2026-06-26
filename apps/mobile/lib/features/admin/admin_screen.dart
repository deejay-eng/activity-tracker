import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Admin Console'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.riskRedLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.riskRed.withOpacity(0.5)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: AppColors.riskRed),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Admin mode is active. You are viewing raw telemetry and debug flags.',
                      style: TextStyle(color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            const Text(
              'FRAUD ENGINE METRICS',
              style: TextStyle(
                color: AppColors.textSecondary,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _buildMetricCard('Tier 1: Physical', '12 triggers today'),
            const SizedBox(height: 8),
            _buildMetricCard('Tier 2: Regularity', '4 triggers today'),
            const SizedBox(height: 8),
            _buildMetricCard('Tier 3: Temporal', '0 triggers today'),
            const SizedBox(height: 8),
            _buildMetricCard('Tier 4: Cross-Modal', '15 triggers today'),
            const SizedBox(height: 8),
            _buildMetricCard('Tier 5: Spectral', '3 triggers today'),
            
            const SizedBox(height: 32),
            
            const Text(
              'FEATURE FLAGS',
              style: TextStyle(
                color: AppColors.textSecondary,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            _buildSwitchCard('Play Integrity Hooks', false),
            const SizedBox(height: 8),
            _buildSwitchCard('App Attest Hooks', false),
            const SizedBox(height: 8),
            _buildSwitchCard('Mock Step Generator', false),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
          Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildSwitchCard(String title, bool value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
          Switch(
            value: value,
            onChanged: (_) {},
            activeColor: AppColors.primaryBlue,
          ),
        ],
      ),
    );
  }
}
