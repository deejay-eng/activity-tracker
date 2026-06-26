import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class StepCounterWidget extends StatelessWidget {
  final int stepCount;
  final double distance;
  final double calories;

  const StepCounterWidget({
    super.key,
    required this.stepCount,
    required this.distance,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'TODAY\'S STEPS',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ShaderMask(
          shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
          child: Text(
            stepCount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 64,
              fontWeight: FontWeight.bold,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSubStat(Icons.location_on, '${distance.toStringAsFixed(1)} km'),
            const SizedBox(width: 24),
            _buildSubStat(Icons.local_fire_department, '${calories.toStringAsFixed(0)} kcal'),
          ],
        ),
      ],
    );
  }

  Widget _buildSubStat(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textTertiary, size: 16),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
