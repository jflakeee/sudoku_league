/// Relay Progress Bar
///
/// Compact progress indicator shown at the top of the game screen
/// during relay mode, showing current stage and overall progress.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/relay_notifier.dart';

class RelayProgressBar extends ConsumerWidget {
  const RelayProgressBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relayState = ref.watch(relayProvider);

    if (!relayState.isActive) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final currentIndex = relayState.currentStageIndex;
    final totalStages = relayState.stages.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.5),
        border: Border(
          bottom: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.trending_up,
              size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            '릴레이',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          // Stage indicators
          ...List.generate(totalStages, (i) {
            final stage = relayState.stages[i];
            final isCompleted = stage.completed;
            final isCurrent = i == currentIndex;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: isCurrent ? 32 : 24,
                height: 20,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green
                      : isCurrent
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                  border: isCurrent
                      ? Border.all(
                          color: theme.colorScheme.primary, width: 2)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${stage.boardSize}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isCompleted || isCurrent
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          // Total score
          Text(
            '${relayState.totalScore}점',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
