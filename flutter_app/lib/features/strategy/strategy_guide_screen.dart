/// Strategy Guide Screen (P4-08)
///
/// Educational encyclopedia of Sudoku solving techniques.
/// Organized by difficulty level with expandable details.

import 'package:flutter/material.dart';

import '../../core/models/strategy_guide.dart';
import '../../core/theme/app_colors.dart';

class StrategyGuideScreen extends StatelessWidget {
  const StrategyGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final strategies = StrategyGuide.allStrategies;

    final grouped = <int, List<StrategyGuide>>{};
    for (final s in strategies) {
      grouped.putIfAbsent(s.difficultyLevel, () => []).add(s);
    }

    final sortedLevels = grouped.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('전략 백과사전')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final level in sortedLevels) ...[
            _SectionHeader(
              level: level,
              label: _levelLabel(level),
              colors: colors,
            ),
            const SizedBox(height: 8),
            ...grouped[level]!.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _StrategyCard(strategy: s, colors: colors),
                )),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  String _levelLabel(int level) {
    switch (level) {
      case 1:
        return '기초';
      case 2:
        return '중급';
      case 3:
        return '고급';
      case 4:
        return '전문가';
      default:
        return '기타';
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final int level;
  final String label;
  final AppColors colors;

  const _SectionHeader({
    required this.level,
    required this.label,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final levelColor = _getLevelColor(level);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: levelColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...List.generate(
                level,
                (_) => Icon(Icons.star, size: 14, color: levelColor),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: levelColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getLevelColor(int level) {
    switch (level) {
      case 1:
        return const Color(0xFF4CAF50);
      case 2:
        return const Color(0xFF2196F3);
      case 3:
        return const Color(0xFFFF9800);
      case 4:
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }
}

class _StrategyCard extends StatelessWidget {
  final StrategyGuide strategy;
  final AppColors colors;

  const _StrategyCard({
    required this.strategy,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          strategy.nameKo,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        subtitle: Text(
          strategy.nameEn,
          style: TextStyle(
            fontSize: 12,
            color: colors.textSecondary,
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              strategy.summaryKo,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: colors.textPrimary,
              ),
            ),
          ),
          if (strategy.relatedStrategies.isNotEmpty) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 6,
                children: [
                  Text(
                    '관련:',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textSecondary,
                    ),
                  ),
                  ...strategy.relatedStrategies.map((id) {
                    final related = StrategyGuide.allStrategies
                        .where((s) => s.id == id)
                        .firstOrNull;
                    return Chip(
                      label: Text(
                        related?.nameKo ?? id,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                      labelPadding:
                          const EdgeInsets.symmetric(horizontal: 6),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
