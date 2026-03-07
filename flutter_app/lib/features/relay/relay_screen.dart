/// Relay Mode Screen
///
/// Entry point for the relay game mode. Shows difficulty selection,
/// stage overview, and transitions to the game screen for each stage.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/game_constants.dart';
import '../../core/models/relay_state.dart';
import '../../core/providers/relay_notifier.dart';

class RelayScreen extends ConsumerStatefulWidget {
  const RelayScreen({super.key});

  @override
  ConsumerState<RelayScreen> createState() => _RelayScreenState();
}

class _RelayScreenState extends ConsumerState<RelayScreen> {
  String _selectedDifficulty = 'normal';

  @override
  Widget build(BuildContext context) {
    final relayState = ref.watch(relayProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('릴레이 모드'),
      ),
      body: relayState.isActive || relayState.isComplete || relayState.isFailed
          ? _buildActiveRelay(context, relayState, theme)
          : _buildSetup(context, theme),
    );
  }

  Widget _buildSetup(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Description
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.trending_up, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text('릴레이 도전',
                          style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '4x4 → 6x6 → 9x9 → 12x12\n'
                    '점점 커지는 보드를 연속으로 클리어하세요!\n'
                    '총 점수가 합산됩니다.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Difficulty selection
          Text('난이도 선택', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['easy', 'normal', 'hard', 'expert'].map((diff) {
              final isSelected = diff == _selectedDifficulty;
              final label = kDifficultyLabels[diff] ?? diff;
              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedDifficulty = diff),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Stage preview
          Text('스테이지', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          ...RelayState.defaultConfig(difficulty: _selectedDifficulty)
              .stages
              .asMap()
              .entries
              .map((entry) => _buildStagePreview(
                    entry.key + 1,
                    entry.value,
                    theme,
                  )),

          const Spacer(),

          // Start button
          FilledButton.icon(
            onPressed: _startRelay,
            icon: const Icon(Icons.play_arrow),
            label: const Text('릴레이 시작'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStagePreview(int number, RelayStage stage, ThemeData theme) {
    return ListTile(
      leading: CircleAvatar(
        radius: 16,
        child: Text('$number'),
      ),
      title: Text('${stage.boardSize}x${stage.boardSize}'),
      subtitle: Text(kDifficultyLabels[stage.difficulty] ?? stage.difficulty),
      dense: true,
    );
  }

  Widget _buildActiveRelay(
      BuildContext context, RelayState relayState, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress
          LinearProgressIndicator(
            value: relayState.progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '${relayState.completedStages}/${relayState.stages.length} 스테이지 완료',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: 24),

          // Stage list
          Expanded(
            child: ListView.builder(
              itemCount: relayState.stages.length,
              itemBuilder: (context, index) {
                final stage = relayState.stages[index];
                final isCurrent = index == relayState.currentStageIndex;
                final isPast = stage.completed;
                final isFuture = !isPast && !isCurrent;

                return Card(
                  color: isCurrent
                      ? theme.colorScheme.primaryContainer
                      : isPast
                          ? theme.colorScheme.surfaceContainerLow
                          : null,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPast
                          ? Colors.green
                          : isCurrent
                              ? theme.colorScheme.primary
                              : theme.colorScheme.surfaceContainerHighest,
                      child: isPast
                          ? const Icon(Icons.check, color: Colors.white,
                              size: 20)
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: isCurrent ? Colors.white : null,
                              ),
                            ),
                    ),
                    title: Text('${stage.boardSize}x${stage.boardSize}'),
                    subtitle: isPast
                        ? Text(
                            '점수: ${stage.score}  시간: ${_formatTime(stage.time)}')
                        : isCurrent && !relayState.isComplete
                            ? const Text('진행 중...')
                            : null,
                    trailing: isFuture
                        ? Icon(Icons.lock_outline,
                            color: theme.colorScheme.outline)
                        : null,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // Summary
          if (relayState.isComplete || relayState.isFailed) ...[
            Card(
              color: relayState.isComplete
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      relayState.isComplete
                          ? Icons.emoji_events
                          : Icons.close,
                      size: 48,
                      color: relayState.isComplete
                          ? Colors.amber
                          : Colors.red,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      relayState.isComplete ? '릴레이 완주!' : '릴레이 실패',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('총 점수: ${relayState.totalScore}'),
                    Text('총 시간: ${_formatTime(relayState.totalTime)}'),
                    Text('총 실수: ${relayState.totalMistakes}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(relayProvider.notifier).reset();
                    },
                    child: const Text('돌아가기'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _startRelay,
                    child: const Text('다시 도전'),
                  ),
                ),
              ],
            ),
          ] else ...[
            // Continue button for active relay
            FilledButton.icon(
              onPressed: () {
                context.push('/game', extra: {'relay': true});
              },
              icon: const Icon(Icons.play_arrow),
              label: Text(
                  '스테이지 ${relayState.currentStageIndex + 1} 시작'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _startRelay() async {
    await ref.read(relayProvider.notifier).startRelay(
          difficulty: _selectedDifficulty,
        );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
