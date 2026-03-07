/// Mission Progress Widget
///
/// Compact widget for the main menu showing daily mission progress.
/// Tappable to navigate to the full MissionScreen.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/mission_notifier.dart';
import '../../core/theme/app_colors.dart';

/// Compact mission progress indicator for the main menu.
///
/// Shows "N/3 일일 미션 완료" with a small progress bar and an
/// optional notification badge for unclaimed rewards.
class MissionProgressWidget extends ConsumerWidget {
  const MissionProgressWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missionSet = ref.watch(missionProvider);
    final colors = Theme.of(context).extension<AppColors>()!;

    final dailyTotal = missionSet.daily.length;
    final dailyDone = missionSet.dailyCompleted;
    final unclaimed = missionSet.dailyUnclaimedCount + missionSet.weeklyUnclaimedCount;
    final progress = dailyTotal > 0 ? dailyDone / dailyTotal : 0.0;

    return Material(
      color: colors.cardBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push('/missions'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Mission icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        Icons.assignment_outlined,
                        color: colors.primary,
                        size: 20,
                      ),
                    ),
                    if (unclaimed > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.red,
                          ),
                          child: Center(
                            child: Text(
                              '$unclaimed',
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Text and progress bar
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$dailyDone/$dailyTotal 일일 미션 완료',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: colors.gridLine.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation(
                          dailyDone == dailyTotal && dailyTotal > 0
                              ? Colors.green
                              : colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textSecondary.withOpacity(0.5),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
