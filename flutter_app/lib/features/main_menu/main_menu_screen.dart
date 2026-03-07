/// Main Menu Screen
///
/// Home screen with new game, continue, daily challenge, weekly challenge,
/// history, import, and print buttons. Shows XP/level badge and active title.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/daily_challenge.dart';
import '../../core/models/user_xp.dart';
import '../../core/providers/storage_provider.dart';
import '../../core/services/title_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/mission_progress_widget.dart';

// ---------------------------------------------------------------------------
// Lightweight providers for main menu data
// ---------------------------------------------------------------------------

/// Whether a saved game exists.
final _hasSavedGameProvider = Provider<bool>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.hasSavedGame();
});

/// User XP data.
final _userXpProvider = Provider<UserXp>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.loadUserXP();
});

/// Active title label.
final _activeTitleProvider = Provider<String>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final titleId = storage.loadActiveTitle() ?? 'beginner';
  const titleService = TitleService();
  return titleService.getTitleLabel(titleId);
});

/// Daily challenge data.
final _dailyChallengeProvider = Provider<DailyChallenge>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final json = storage.loadDailyChallenge();
  if (json == null) return const DailyChallenge();
  return DailyChallenge.fromJson(json);
});

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final hasSaved = ref.watch(_hasSavedGameProvider);
    final userXp = ref.watch(_userXpProvider);
    final activeTitle = ref.watch(_activeTitleProvider);
    final daily = ref.watch(_dailyChallengeProvider);

    final levelInfo = userXp.levelInfo;
    final todayStr = DateTime.now().toIso8601String().split('T').first;
    final isDailyDone = daily.isDateCompleted(todayStr);

    return Scaffold(
      backgroundColor: colors.bgMain,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // App title
              Text(
                'Sudoku League',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),

              // Level badge + title
              _LevelBadge(
                level: levelInfo.level,
                progress: levelInfo.progress,
                currentXP: levelInfo.currentXP,
                nextLevelXP: levelInfo.nextLevelXP,
                activeTitle: activeTitle,
                colors: colors,
              ),

              const SizedBox(height: 32),

              // New Game button (primary)
              _MenuButton(
                icon: Icons.play_arrow_rounded,
                label: '새 게임',
                isPrimary: true,
                colors: colors,
                onTap: () => context.push('/mode-select'),
              ),
              const SizedBox(height: 12),

              // Continue game
              _MenuButton(
                icon: Icons.refresh_rounded,
                label: '게임 계속하기',
                enabled: hasSaved,
                colors: colors,
                onTap: hasSaved
                    ? () => context.push('/game', extra: {'loadSaved': true})
                    : null,
              ),
              const SizedBox(height: 16),

              // Daily Challenge card
              _ChallengeCard(
                icon: Icons.calendar_today_rounded,
                title: '일일 도전',
                subtitle: isDailyDone ? '오늘 완료!' : '오늘의 퍼즐에 도전하세요',
                trailing: isDailyDone
                    ? Icon(Icons.check_circle_rounded, color: Colors.green.shade400, size: 28)
                    : null,
                streakCount: daily.streak,
                colors: colors,
                onTap: () => context.push('/game', extra: {'mode': 'daily'}),
              ),
              const SizedBox(height: 12),

              // Weekly Challenge card
              _ChallengeCard(
                icon: Icons.emoji_events_rounded,
                title: '주간 챌린지',
                subtitle: '이번 주 특별 퍼즐',
                colors: colors,
                onTap: () => context.push('/game', extra: {'mode': 'weekly'}),
              ),
              const SizedBox(height: 12),

              // Mission progress
              const MissionProgressWidget(),
              const SizedBox(height: 16),

              // Bottom row: History + Print
              Row(
                children: [
                  Expanded(
                    child: _MenuButton(
                      icon: Icons.history_rounded,
                      label: '게임 기록',
                      colors: colors,
                      onTap: () => context.push('/history'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MenuButton(
                      icon: Icons.print_rounded,
                      label: '인쇄',
                      colors: colors,
                      onTap: () => context.push('/mode-select', extra: {'forPrint': true}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Import puzzle
              _MenuButton(
                icon: Icons.download_rounded,
                label: '퍼즐 가져오기',
                colors: colors,
                onTap: () {
                  // TODO: Import puzzle dialog
                },
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Level Badge
// ---------------------------------------------------------------------------

class _LevelBadge extends StatelessWidget {
  final int level;
  final double progress;
  final int currentXP;
  final int nextLevelXP;
  final String activeTitle;
  final AppColors colors;

  const _LevelBadge({
    required this.level,
    required this.progress,
    required this.currentXP,
    required this.nextLevelXP,
    required this.activeTitle,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Level circle
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.primaryDark],
              ),
            ),
            child: Center(
              child: Text(
                '$level',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: colors.surface,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Level info + progress
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lv.$level  $activeTitle',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 140,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: colors.gridLine.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation(colors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$currentXP / $nextLevelXP XP',
                style: TextStyle(
                  fontSize: 11,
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
// Challenge Card
// ---------------------------------------------------------------------------

class _ChallengeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final int? streakCount;
  final AppColors colors;
  final VoidCallback? onTap;

  const _ChallengeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.streakCount,
    required this.colors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.cardBackground,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryLight.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colors.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        if (streakCount != null && streakCount! > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$streakCount일 연속',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textSecondary.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu Button
// ---------------------------------------------------------------------------

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final bool enabled;
  final AppColors colors;
  final VoidCallback? onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    this.isPrimary = false,
    this.enabled = true,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveEnabled = enabled && onTap != null;

    return SizedBox(
      width: double.infinity,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: effectiveEnabled ? 1.0 : 0.45,
        child: isPrimary
            ? FilledButton.icon(
                onPressed: effectiveEnabled ? onTap : null,
                icon: Icon(icon),
                label: Text(label),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.surface,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              )
            : OutlinedButton.icon(
                onPressed: effectiveEnabled ? onTap : null,
                icon: Icon(icon),
                label: Text(label),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.gridLine),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
      ),
    );
  }
}
