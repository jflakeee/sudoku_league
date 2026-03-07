/// Daily Challenge Screen
///
/// Shows today's challenge status (complete/incomplete), streak count,
/// and a simple calendar view for the current month.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/daily_challenge.dart';
import '../../core/providers/storage_provider.dart';
import '../../core/theme/app_colors.dart';

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

final _dailyChallengeProvider = Provider<DailyChallenge>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final json = storage.loadDailyChallenge();
  if (json == null) return const DailyChallenge();
  return DailyChallenge.fromJson(json);
});

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class DailyScreen extends ConsumerWidget {
  const DailyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final daily = ref.watch(_dailyChallengeProvider);
    final now = DateTime.now();
    final todayStr = now.toIso8601String().split('T').first;
    final isDone = daily.isDateCompleted(todayStr);

    return Scaffold(
      backgroundColor: colors.bgMain,
      appBar: AppBar(
        title: const Text('일일 도전'),
        backgroundColor: colors.bgMain,
        foregroundColor: colors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          children: [
            // Today's challenge card
            _TodayCard(
              isDone: isDone,
              streak: daily.streak,
              totalCompleted: daily.totalCompleted,
              colors: colors,
              onPlay: () => context.push('/game', extra: {'mode': 'daily'}),
            ),

            const SizedBox(height: 24),

            // Streak info
            _StreakBanner(
              streak: daily.streak,
              colors: colors,
            ),

            const SizedBox(height: 24),

            // Calendar view for current month
            _MonthCalendar(
              year: now.year,
              month: now.month,
              completedDates: daily.completed.toSet(),
              colors: colors,
            ),

            const SizedBox(height: 24),

            // Stats summary
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: '총 완료',
                    value: '${daily.totalCompleted}',
                    icon: Icons.check_circle_outline_rounded,
                    colors: colors,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: '최고 연속',
                    value: '${daily.streak}일',
                    icon: Icons.local_fire_department_rounded,
                    colors: colors,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Today Card
// ---------------------------------------------------------------------------

class _TodayCard extends StatelessWidget {
  final bool isDone;
  final int streak;
  final int totalCompleted;
  final AppColors colors;
  final VoidCallback? onPlay;

  const _TodayCard({
    required this.isDone,
    required this.streak,
    required this.totalCompleted,
    required this.colors,
    this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: isDone
            ? Border.all(color: Colors.green.shade300, width: 2)
            : Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Column(
        children: [
          // Status icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone
                  ? Colors.green.shade50
                  : colors.primaryLight.withOpacity(0.1),
            ),
            child: Icon(
              isDone
                  ? Icons.check_circle_rounded
                  : Icons.calendar_today_rounded,
              size: 40,
              color: isDone ? Colors.green.shade400 : colors.primary,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            '오늘의 도전',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isDone ? '오늘의 도전을 완료했습니다!' : '오늘의 퍼즐에 도전해보세요',
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: isDone ? null : onPlay,
              icon: Icon(isDone ? Icons.check_rounded : Icons.play_arrow_rounded),
              label: Text(isDone ? '완료' : '플레이'),
              style: FilledButton.styleFrom(
                backgroundColor: isDone ? Colors.green.shade400 : colors.primary,
                foregroundColor: colors.surface,
                disabledBackgroundColor: Colors.green.shade200,
                disabledForegroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Streak Banner
// ---------------------------------------------------------------------------

class _StreakBanner extends StatelessWidget {
  final int streak;
  final AppColors colors;

  const _StreakBanner({
    required this.streak,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    if (streak == 0) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.shade100,
            Colors.amber.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            color: Colors.orange.shade700,
            size: 28,
          ),
          const SizedBox(width: 8),
          Text(
            '$streak일 연속 달성!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.orange.shade800,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Month Calendar
// ---------------------------------------------------------------------------

class _MonthCalendar extends StatelessWidget {
  final int year;
  final int month;
  final Set<String> completedDates;
  final AppColors colors;

  const _MonthCalendar({
    required this.year,
    required this.month,
    required this.completedDates,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    // Monday = 1 ... Sunday = 7; we want Monday start
    final startWeekday = firstDay.weekday; // 1=Mon

    final todayStr = DateTime.now().toIso8601String().split('T').first;

    const weekdayLabels = ['월', '화', '수', '목', '금', '토', '일'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Column(
        children: [
          // Month title
          Text(
            '$year년 $month월',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),

          // Weekday headers
          Row(
            children: weekdayLabels.map((label) {
              return Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // Day grid
          ...List.generate(_weekCount(startWeekday, daysInMonth), (weekIdx) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: List.generate(7, (dayIdx) {
                  final dayNum = weekIdx * 7 + dayIdx - (startWeekday - 1) + 1;
                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 36));
                  }

                  final dateStr =
                      '$year-${month.toString().padLeft(2, '0')}-${dayNum.toString().padLeft(2, '0')}';
                  final isCompleted = completedDates.contains(dateStr);
                  final isToday = dateStr == todayStr;

                  return Expanded(
                    child: Container(
                      height: 36,
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted
                            ? Colors.green.shade400
                            : isToday
                                ? colors.primaryLight.withOpacity(0.2)
                                : Colors.transparent,
                        border: isToday && !isCompleted
                            ? Border.all(color: colors.primary, width: 1.5)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$dayNum',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                            color: isCompleted
                                ? Colors.white
                                : isToday
                                    ? colors.primary
                                    : colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  int _weekCount(int startWeekday, int daysInMonth) {
    return ((startWeekday - 1 + daysInMonth) / 7).ceil();
  }
}

// ---------------------------------------------------------------------------
// Stat Card
// ---------------------------------------------------------------------------

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final AppColors colors;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: colors.primary, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
