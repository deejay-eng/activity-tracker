import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';

class FraudLogScreen extends ConsumerWidget {
  const FraudLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final markedChunksAsync = ref.watch(dailyMarkedChunksProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Fraud Log'),
      ),
      body: markedChunksAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
        error: (err, __) => Center(
          child: Text(
            'Error loading fraud log: $err',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        data: (markedChunks) {
          // Filter to only show flagged (non-green) chunks
          final flaggedChunks = markedChunks
              .where((c) => (c['risk_label'] as String? ?? 'green') != 'green')
              .toList();

          if (flaggedChunks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 80,
                    color: AppColors.success.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'No Fraud Flags Detected',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      'All your step data for today looks legitimate. '
                      'Flagged chunks will appear here once the backend '
                      'fraud engine analyzes your data.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: flaggedChunks.length,
            itemBuilder: (context, index) {
              final chunk = flaggedChunks[index];
              final riskLabel = chunk['risk_label'] as String? ?? 'yellow';
              final score = chunk['composite_score'] as int? ?? 0;
              final chunkIndex = chunk['chunk_index'] as int? ?? 0;
              final flags = chunk['flags_json'] as Map<String, dynamic>? ?? {};

              // Determine color from risk label
              Color color;
              switch (riskLabel) {
                case 'red':
                  color = AppColors.riskRed;
                  break;
                case 'orange':
                  color = AppColors.riskOrange;
                  break;
                case 'yellow':
                  color = AppColors.riskYellow;
                  break;
                default:
                  color = AppColors.riskGreen;
              }

              // Compute the time from chunk index
              final hour = (chunkIndex * 5) ~/ 60;
              final minute = (chunkIndex * 5) % 60;
              final period = hour >= 12 ? 'PM' : 'AM';
              final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
              final time = '$displayHour:${minute.toString().padLeft(2, '0')} $period';

              // Build flag description
              String flagDescription = 'Flagged for review';
              if (flags.isNotEmpty) {
                final flagNames = flags.keys.take(2).join(', ');
                flagDescription = flagNames;
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => context.push(
                      '${AppRoutes.chunkDetail}/${chunk['chunk_id']}'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: color.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            score.toString(),
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                flagDescription,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Chunk #$chunkIndex • $time',
                                style: const TextStyle(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            riskLabel.toUpperCase(),
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
