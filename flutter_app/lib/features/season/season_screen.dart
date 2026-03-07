/// Season Screen (P3-06)
///
/// Displays the current season tier, progress, and rewards.

import 'package:flutter/material.dart';

import '../../core/models/season.dart';
import '../../core/theme/app_colors.dart';

class SeasonScreen extends StatelessWidget {
  const SeasonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    // Default demo data — will be replaced by provider
    const progress = SeasonProgress(
      seasonId: 'season_1',
      points: 0,
      tier: SeasonTier.bronze,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('시즌')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Current tier card
          _TierCard(progress: progress, colors: colors),
          const SizedBox(height: 24),

          // Tier progress
          _TierProgressBar(progress: progress, colors: colors),
          const SizedBox(height: 24),

          // Tier list
          Text(
            '티어 목록',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...SeasonTier.values.map((tier) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TierListItem(
                  tier: tier,
                  currentTier: progress.tier,
                  colors: colors,
                ),
              )),
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  final SeasonProgress progress;
  final AppColors colors;

  const _TierCard({required this.progress, required this.colors});

  @override
  Widget build(BuildContext context) {
    final tierColor = _tierColor(progress.tier);
    final tierIcon = _tierIcon(progress.tier);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tierColor.withOpacity(0.2), tierColor.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tierColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(tierIcon, size: 48, color: tierColor),
          const SizedBox(height: 12),
          Text(
            _tierName(progress.tier),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: tierColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${progress.points} 포인트',
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TierProgressBar extends StatelessWidget {
  final SeasonProgress progress;
  final AppColors colors;

  const _TierProgressBar({required this.progress, required this.colors});

  @override
  Widget build(BuildContext context) {
    final currentThreshold =
        seasonTierThresholds[progress.tier] ?? 0;
    final nextTierIndex = progress.tier.index + 1;
    final nextTier = nextTierIndex < SeasonTier.values.length
        ? SeasonTier.values[nextTierIndex]
        : null;
    final nextThreshold = nextTier != null
        ? (seasonTierThresholds[nextTier] ?? 0)
        : currentThreshold;

    final range = nextThreshold - currentThreshold;
    final prog = range > 0
        ? ((progress.points - currentThreshold) / range).clamp(0.0, 1.0)
        : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _tierName(progress.tier),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            if (nextTier != null)
              Text(
                _tierName(nextTier),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: prog,
            minHeight: 10,
            backgroundColor: colors.gridLine.withOpacity(0.3),
            valueColor:
                AlwaysStoppedAnimation(_tierColor(progress.tier)),
          ),
        ),
        const SizedBox(height: 4),
        if (nextTier != null)
          Text(
            '다음 티어까지 ${nextThreshold - progress.points} 포인트',
            style: TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
            ),
          ),
      ],
    );
  }
}

class _TierListItem extends StatelessWidget {
  final SeasonTier tier;
  final SeasonTier currentTier;
  final AppColors colors;

  const _TierListItem({
    required this.tier,
    required this.currentTier,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrentOrAbove = tier.index <= currentTier.index;
    final tierColor = _tierColor(tier);
    final threshold = seasonTierThresholds[tier] ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCurrentOrAbove
            ? tierColor.withOpacity(0.08)
            : colors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tier == currentTier
              ? tierColor
              : colors.gridLine.withOpacity(0.3),
          width: tier == currentTier ? 2 : 0.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _tierIcon(tier),
            color: isCurrentOrAbove ? tierColor : colors.textSecondary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _tierName(tier),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isCurrentOrAbove ? tierColor : colors.textSecondary,
              ),
            ),
          ),
          Text(
            '$threshold+',
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
            ),
          ),
          if (isCurrentOrAbove) ...[
            const SizedBox(width: 8),
            Icon(Icons.check_circle, size: 20, color: tierColor),
          ],
        ],
      ),
    );
  }
}

// Shared helpers
String _tierName(SeasonTier tier) {
  switch (tier) {
    case SeasonTier.bronze:
      return '브론즈';
    case SeasonTier.silver:
      return '실버';
    case SeasonTier.gold:
      return '골드';
    case SeasonTier.platinum:
      return '플래티넘';
    case SeasonTier.diamond:
      return '다이아몬드';
  }
}

Color _tierColor(SeasonTier tier) {
  switch (tier) {
    case SeasonTier.bronze:
      return const Color(0xFFCD7F32);
    case SeasonTier.silver:
      return const Color(0xFFC0C0C0);
    case SeasonTier.gold:
      return const Color(0xFFFFD700);
    case SeasonTier.platinum:
      return const Color(0xFF00CED1);
    case SeasonTier.diamond:
      return const Color(0xFFB9F2FF);
  }
}

IconData _tierIcon(SeasonTier tier) {
  switch (tier) {
    case SeasonTier.bronze:
      return Icons.shield_outlined;
    case SeasonTier.silver:
      return Icons.shield;
    case SeasonTier.gold:
      return Icons.workspace_premium;
    case SeasonTier.platinum:
      return Icons.military_tech;
    case SeasonTier.diamond:
      return Icons.diamond;
  }
}
