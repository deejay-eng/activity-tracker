import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';

class RiskRingWidget extends StatelessWidget {
  final int greenCount;
  final int yellowCount;
  final int orangeCount;
  final int redCount;

  const RiskRingWidget({
    super.key,
    required this.greenCount,
    required this.yellowCount,
    required this.orangeCount,
    required this.redCount,
  });

  @override
  Widget build(BuildContext context) {
    final total = greenCount + yellowCount + orangeCount + redCount;
    final hasData = total > 0;

    return SizedBox(
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 70,
              sections: hasData
                  ? [
                      if (greenCount > 0)
                        PieChartSectionData(
                          color: AppColors.riskGreen,
                          value: greenCount.toDouble(),
                          title: '',
                          radius: 15,
                        ),
                      if (yellowCount > 0)
                        PieChartSectionData(
                          color: AppColors.riskYellow,
                          value: yellowCount.toDouble(),
                          title: '',
                          radius: 15,
                        ),
                      if (orangeCount > 0)
                        PieChartSectionData(
                          color: AppColors.riskOrange,
                          value: orangeCount.toDouble(),
                          title: '',
                          radius: 15,
                        ),
                      if (redCount > 0)
                        PieChartSectionData(
                          color: AppColors.riskRed,
                          value: redCount.toDouble(),
                          title: '',
                          radius: 15,
                        ),
                    ]
                  : [
                      PieChartSectionData(
                        color: AppColors.surfaceLight,
                        value: 1,
                        title: '',
                        radius: 15,
                      ),
                    ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hasData ? '$total' : '0',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Chunks',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
