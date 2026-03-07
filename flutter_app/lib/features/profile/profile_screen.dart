/// Profile Screen
///
/// Shows level badge, XP progress bar, active title, and navigation
/// menu to tutorial, stats, awards, ranking, and settings.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/user_xp.dart';
import '../../core/providers/storage_provider.dart';
import '../../core/services/title_service.dart';
import '../../core/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final _userXpProvider = Provider<UserXp>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.loadUserXP();
});

final _activeTitleProvider = Provider<String>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.loadActiveTitle() ?? 'beginner';
});

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final userXp = ref.watch(_userXpProvider);
    final activeTitleId = ref.watch(_activeTitleProvider);
    final levelInfo = userXp.levelInfo;

    const titleService = TitleService();
    final titleLabel = titleService.getTitleLabel(activeTitleId);
    final titleDef = titleService.getTitleDef(activeTitleId);

    return Scaffold(
      backgroundColor: colors.bgMain,
      appBar: AppBar(
        title: const Text('프로필'),
        backgroundColor: colors.bgMain,
        foregroundColor: colors.textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        children: [
          // Profile card with level badge and XP
          _ProfileCard(
            level: levelInfo.level,
            progress: levelInfo.progress,
            currentXP: levelInfo.currentXP,
            nextLevelXP: levelInfo.nextLevelXP,
            totalXP: userXp.totalXP,
            titleLabel: titleLabel,
            titleDescription: titleDef?.description ?? '',
            colors: colors,
          ),
          const SizedBox(height: 24),

          // Menu section header
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              '메뉴',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ),

          // Menu list
          _MenuSection(
            colors: colors,
            items: [
              _MenuItem(
                icon: Icons.school_rounded,
                label: '튜토리얼',
                subtitle: '스도쿠 기초 배우기',
                onTap: () => context.push('/tutorial'),
              ),
              _MenuItem(
                icon: Icons.bar_chart_rounded,
                label: '통계',
                subtitle: '게임 기록 및 분석',
                onTap: () => context.push('/stats'),
              ),
              _MenuItem(
                icon: Icons.emoji_events_rounded,
                label: '어워드',
                subtitle: '업적 및 칭호',
                onTap: () => context.push('/awards'),
              ),
              _MenuItem(
                icon: Icons.leaderboard_rounded,
                label: '랭킹',
                subtitle: '글로벌 순위',
                onTap: () => context.push('/ranking'),
              ),
              _MenuItem(
                icon: Icons.settings_rounded,
                label: '설정',
                subtitle: '소리, 테마, 언어 등',
                onTap: () => context.push('/settings'),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile Card
// ---------------------------------------------------------------------------

class _ProfileCard extends StatelessWidget {
  final int level;
  final double progress;
  final int currentXP;
  final int nextLevelXP;
  final int totalXP;
  final String titleLabel;
  final String titleDescription;
  final AppColors colors;

  const _ProfileCard({
    required this.level,
    required this.progress,
    required this.currentXP,
    required this.nextLevelXP,
    required this.totalXP,
    required this.titleLabel,
    required this.titleDescription,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Column(
        children: [
          // Level badge (large circle)
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.primaryDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withOpacity(0.3),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Lv.',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: colors.surface.withOpacity(0.8),
                      height: 1.0,
                    ),
                  ),
                  Text(
                    '$level',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: colors.surface,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Active title
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: colors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.primary.withOpacity(0.2)),
            ),
            child: Text(
              titleLabel,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.primary,
              ),
            ),
          ),
          if (titleDescription.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              titleDescription,
              style: TextStyle(
                fontSize: 12,
                color: colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 20),

          // XP progress bar
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '경험치',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    '$currentXP / $nextLevelXP XP',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: colors.gridLine.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation(colors.primary),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '총 $totalXP XP 획득',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu Section
// ---------------------------------------------------------------------------

class _MenuItem {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    this.subtitle,
    this.onTap,
  });
}

class _MenuSection extends StatelessWidget {
  final AppColors colors;
  final List<_MenuItem> items;

  const _MenuSection({
    required this.colors,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isLast = index == items.length - 1;

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: item.onTap,
                  borderRadius: BorderRadius.vertical(
                    top: index == 0
                        ? const Radius.circular(16)
                        : Radius.zero,
                    bottom: isLast
                        ? const Radius.circular(16)
                        : Radius.zero,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colors.primaryLight.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: colors.textPrimary,
                                ),
                              ),
                              if (item.subtitle != null)
                                Text(
                                  item.subtitle!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.textSecondary.withOpacity(0.5),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Divider(
                  height: 0.5,
                  indent: 66,
                  color: colors.gridLine.withOpacity(0.5),
                ),
            ],
          );
        }),
      ),
    );
  }
}
