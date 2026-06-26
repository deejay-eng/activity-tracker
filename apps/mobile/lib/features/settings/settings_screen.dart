import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('SYNCHRONIZATION'),
          _buildListTile(
            title: 'Sync Frequency',
            subtitle: 'Every 15 minutes',
            icon: Icons.sync,
            onTap: () {},
          ),
          _buildListTile(
            title: 'Force Sync Now',
            subtitle: 'Last synced 2 min ago',
            icon: Icons.cloud_upload,
            onTap: () {},
          ),
          const SizedBox(height: 32),
          
          _buildSectionHeader('SECURITY & DATA'),
          _buildListTile(
            title: 'Data Retention Policy',
            subtitle: 'Zero deletion enforced',
            icon: Icons.security,
            onTap: () {},
          ),
          _buildListTile(
            title: 'Device ID',
            subtitle: 'Pixel 8 • android-x86_64',
            icon: Icons.phone_android,
            onTap: () {},
          ),
          const SizedBox(height: 32),
          
          _buildSectionHeader('SYSTEM'),
          _buildListTile(
            title: 'Background Service',
            subtitle: 'Running (PID: 1403)',
            icon: Icons.memory,
            onTap: () {},
            trailing: Switch(
              value: true,
              onChanged: (val) {},
              activeColor: AppColors.primaryBlue,
            ),
          ),
          _buildListTile(
            title: 'App Version',
            subtitle: '1.0.0 (Build 12)',
            icon: Icons.info_outline,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textSecondary,
          letterSpacing: 2,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
      trailing: trailing ?? const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
