import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';

class ChunkExplorerScreen extends ConsumerWidget {
  const ChunkExplorerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rawChunksAsync = ref.watch(dailyRawChunksProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Daily Chunks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              // Show date picker
            },
          ),
        ],
      ),
      body: rawChunksAsync.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primaryBlue),
              SizedBox(height: 16),
              Text(
                'Loading chunks from Health Connect...',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        error: (err, __) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.riskRed),
              const SizedBox(height: 16),
              Text(
                'Error loading chunks',
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                err.toString(),
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        data: (chunks) {
          // Build a map of chunkIndex -> chunk data for quick lookup
          final chunkMap = <int, Map<String, dynamic>>{};
          for (final chunk in chunks) {
            chunkMap[chunk['chunk_index'] as int] = chunk;
          }

          // Determine how many chunks have elapsed today
          final now = DateTime.now();
          final minutesSinceMidnight = now.hour * 60 + now.minute;
          final currentChunkIndex = minutesSinceMidnight ~/ AppConstants.chunkDurationMinutes;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                        label: 'Collected',
                        value: '${chunks.length}',
                        color: AppColors.primaryBlue,
                      ),
                      _StatItem(
                        label: 'With Steps',
                        value: '${chunks.where((c) {
                          final health = c['health_data_json'];
                          return health is Map && (health['totalSteps'] as int? ?? 0) > 0;
                        }).length}',
                        color: AppColors.success,
                      ),
                      _StatItem(
                        label: 'Elapsed',
                        value: '${currentChunkIndex + 1}',
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              // Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 12,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: AppConstants.chunksPerDay,
                  itemBuilder: (context, index) {
                    final chunk = chunkMap[index];
                    Color color;

                    if (index > currentChunkIndex) {
                      // Future chunk — dim/empty
                      color = AppColors.surfaceLight.withOpacity(0.3);
                    } else if (chunk == null) {
                      // Elapsed but no data collected
                      color = AppColors.surfaceLight;
                    } else {
                      // Has data — color based on steps
                      final health = chunk['health_data_json'];
                      final steps = (health is Map) ? (health['totalSteps'] as int? ?? 0) : 0;
                      if (steps > 100) {
                        color = AppColors.riskGreen; // Active chunk
                      } else if (steps > 0) {
                        color = AppColors.riskYellow; // Low activity
                      } else {
                        color = AppColors.riskGreen.withOpacity(0.4); // Idle/rest chunk
                      }
                    }

                    return Tooltip(
                      message: _chunkTooltip(index, chunk),
                      child: InkWell(
                        onTap: chunk != null
                            ? () => context.push(
                                '${AppRoutes.chunkDetail}/${chunk['chunk_id']}')
                            : null,
                        child: Container(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Legend
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LegendItem(color: AppColors.riskGreen, label: 'Active'),
                    const SizedBox(width: 16),
                    _LegendItem(color: AppColors.riskYellow, label: 'Low'),
                    const SizedBox(width: 16),
                    _LegendItem(color: AppColors.riskGreen.withOpacity(0.4), label: 'Idle'),
                    const SizedBox(width: 16),
                    _LegendItem(color: AppColors.surfaceLight, label: 'No Data'),
                    const SizedBox(width: 16),
                    _LegendItem(color: AppColors.surfaceLight.withOpacity(0.3), label: 'Future'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _chunkTooltip(int index, Map<String, dynamic>? chunk) {
    final hour = (index * AppConstants.chunkDurationMinutes) ~/ 60;
    final minute = (index * AppConstants.chunkDurationMinutes) % 60;
    final time = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

    if (chunk == null) return 'Chunk $index ($time) — No data';

    final health = chunk['health_data_json'];
    final steps = (health is Map) ? (health['totalSteps'] as int? ?? 0) : 0;
    return 'Chunk $index ($time) — $steps steps';
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
        ),
      ],
    );
  }
}
