/// Mission Screen
///
/// Displays daily and weekly missions in a tabbed layout.
/// Each mission shows title, description, progress bar, XP reward,
/// and a claim button when completed.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/mission.dart';
import '../../core/providers/mission_notifier.dart';
import '../../core/services/mission_service.dart';
import '../../core/theme/app_colors.dart';

class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key});

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _countdownTimer;
  Duration _dailyCountdown = Duration.zero;
  Duration _weeklyCountdown = Duration.zero;
  static const _service = MissionService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _updateCountdowns();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateCountdowns(),
    );
  }

  void _updateCountdowns() {
    if (!mounted) return;
    final now = DateTime.now();
    setState(() {
      _dailyCountdown = _service.timeUntilDailyReset(now);
      _weeklyCountdown = _service.timeUntilWeeklyReset(now);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final missionSet = ref.watch(missionProvider);
    final colors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('미션'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('일일 미션'),
                  if (missionSet.dailyUnclaimedCount > 0) ...[
                    const SizedBox(width: 6),
                    _BadgeCount(count: missionSet.dailyUnclaimedCount),
                  ],
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('주간 미션'),
                  if (missionSet.weeklyUnclaimedCount > 0) ...[
                    const SizedBox(width: 6),
                    _BadgeCount(count: missionSet.weeklyUnclaimedCount),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MissionList(
            missions: missionSet.daily,
            resetLabel: '초기화까지',
            countdown: _dailyCountdown,
            completedCount: missionSet.dailyCompleted,
            totalCount: missionSet.daily.length,
            colors: colors,
            onClaim: _claimMission,
          ),
          _MissionList(
            missions: missionSet.weekly,
            resetLabel: '초기화까지',
            countdown: _weeklyCountdown,
            completedCount: missionSet.weeklyCompleted,
            totalCount: missionSet.weekly.length,
            colors: colors,
            onClaim: _claimMission,
          ),
        ],
      ),
    );
  }

  void _claimMission(String missionId) {
    final xp = ref.read(missionProvider.notifier).claimMission(missionId);
    if (xp > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('+$xp XP 획득!'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Badge count indicator
// ---------------------------------------------------------------------------

class _BadgeCount extends StatelessWidget {
  final int count;

  const _BadgeCount({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mission list (daily or weekly tab content)
// ---------------------------------------------------------------------------

class _MissionList extends StatelessWidget {
  final List<Mission> missions;
  final String resetLabel;
  final Duration countdown;
  final int completedCount;
  final int totalCount;
  final AppColors colors;
  final void Function(String missionId) onClaim;

  const _MissionList({
    required this.missions,
    required this.resetLabel,
    required this.countdown,
    required this.completedCount,
    required this.totalCount,
    required this.colors,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Progress summary + countdown timer
        _MissionSummaryCard(
          completedCount: completedCount,
          totalCount: totalCount,
          resetLabel: resetLabel,
          countdown: countdown,
          colors: colors,
        ),
        const SizedBox(height: 16),

        // Mission cards
        if (missions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                '미션을 불러오는 중...',
                style: TextStyle(color: colors.textSecondary),
              ),
            ),
          )
        else
          ...missions.map((mission) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MissionCard(
                  mission: mission,
                  colors: colors,
                  onClaim: () => onClaim(mission.id),
                ),
              )),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Mission summary card with countdown
// ---------------------------------------------------------------------------

class _MissionSummaryCard extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final String resetLabel;
  final Duration countdown;
  final AppColors colors;

  const _MissionSummaryCard({
    required this.completedCount,
    required this.totalCount,
    required this.resetLabel,
    required this.countdown,
    required this.colors,
  });

  String _formatCountdown(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedCount / $totalCount 완료',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined,
                      size: 16, color: colors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    '$resetLabel ${_formatCountdown(countdown)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: colors.gridLine.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation(
                completedCount == totalCount
                    ? Colors.green
                    : colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Single mission card
// ---------------------------------------------------------------------------

class _MissionCard extends StatelessWidget {
  final Mission mission;
  final AppColors colors;
  final VoidCallback onClaim;

  const _MissionCard({
    required this.mission,
    required this.colors,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    final isClaimed = mission.claimed;
    final isComplete = mission.completed;
    final canClaim = isComplete && !isClaimed;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isClaimed
            ? colors.cardBackground.withOpacity(0.6)
            : colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: canClaim
              ? Colors.amber.shade600
              : isClaimed
                  ? colors.gridLine.withOpacity(0.3)
                  : colors.gridLine,
          width: canClaim ? 2 : 0.5,
        ),
        boxShadow: canClaim
            ? [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.2),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              // Status icon
              _StatusIcon(
                isComplete: isComplete,
                isClaimed: isClaimed,
                colors: colors,
              ),
              const SizedBox(width: 12),

              // Title and description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.titleKo,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isClaimed
                            ? colors.textSecondary
                            : colors.textPrimary,
                        decoration:
                            isClaimed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mission.descriptionKo,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // XP reward badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isClaimed
                      ? Colors.grey.shade200
                      : colors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+${mission.xpReward} XP',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isClaimed ? Colors.grey : colors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Progress bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: mission.progress,
                    minHeight: 6,
                    backgroundColor: colors.gridLine.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation(
                      isClaimed
                          ? Colors.grey
                          : isComplete
                              ? Colors.green
                              : colors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${mission.current}/${mission.target}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),

          // Claim button
          if (canClaim) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onClaim,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.amber.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  '보상 받기',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status icon
// ---------------------------------------------------------------------------

class _StatusIcon extends StatelessWidget {
  final bool isComplete;
  final bool isClaimed;
  final AppColors colors;

  const _StatusIcon({
    required this.isComplete,
    required this.isClaimed,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    if (isClaimed) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.shade300,
        ),
        child: const Icon(Icons.check, size: 20, color: Colors.grey),
      );
    }

    if (isComplete) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Colors.amber.shade400, Colors.amber.shade700],
          ),
        ),
        child: const Icon(Icons.star_rounded, size: 22, color: Colors.white),
      );
    }

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.primary.withOpacity(0.1),
      ),
      child: Icon(
        Icons.flag_outlined,
        size: 20,
        color: colors.primary,
      ),
    );
  }
}
