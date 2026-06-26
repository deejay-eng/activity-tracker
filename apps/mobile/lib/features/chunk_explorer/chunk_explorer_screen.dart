import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';

class ChunkExplorerScreen extends ConsumerWidget {
  const ChunkExplorerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('288 Daily Chunks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              // Show date picker
            },
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 12,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: 288,
        itemBuilder: (context, index) {
          // Mock data: early morning is clean/sleep, daytime has some flags
          Color color;
          if (index < 70) {
            color = AppColors.riskGreen; // Sleep
          } else if (index % 45 == 0) {
            color = AppColors.riskRed; // Synthetic flags
          } else if (index % 12 == 0) {
            color = AppColors.riskOrange;
          } else if (index % 7 == 0) {
            color = AppColors.riskYellow;
          } else {
            color = AppColors.riskGreen;
          }

          return InkWell(
            onTap: () {
              context.push('${AppRoutes.chunkDetail}/$index');
            },
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        },
      ),
    );
  }
}
