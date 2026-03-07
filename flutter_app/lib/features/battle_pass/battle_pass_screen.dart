/// Battle Pass Screen (P4-06)
///
/// Displays the season battle pass with level progression,
/// free and premium reward tracks.

import 'package:flutter/material.dart';

import '../../core/models/battle_pass.dart';
import '../../core/theme/app_colors.dart';

class BattlePassScreen extends StatelessWidget {
  const BattlePassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    // Default demo data — will be replaced by provider
    const battlePass = BattlePass(
      seasonId: 'season_1',
      currentLevel: 1,
      currentXP: 0,
      rewards: [
        BattlePassReward(level: 1, name: '10 XP 보너스', description: '추가 XP 획득', type: 'xp', value: 10),
        BattlePassReward(level: 5, name: '힌트 3개', description: '무료 힌트', type: 'hints', value: 3),
        BattlePassReward(level: 10, name: '오션 테마', description: '바다 테마 잠금 해제', type: 'theme', value: 'ocean', isPremium: true),
        BattlePassReward(level: 15, name: '초보자 칭호', description: '프로필 칭호', type: 'title', value: '초보자'),
        BattlePassReward(level: 20, name: '50 XP 보너스', description: '추가 XP 획득', type: 'xp', value: 50),
        BattlePassReward(level: 25, name: '포레스트 테마', description: '숲 테마 잠금 해제', type: 'theme', value: 'forest', isPremium: true),
        BattlePassReward(level: 30, name: '스피드 뱃지', description: '빠른 완료 뱃지', type: 'badge', value: 'speed'),
        BattlePassReward(level: 40, name: '프리미엄 뱃지', description: '시즌 한정 뱃지', type: 'badge', value: 'season_1', isPremium: true),
        BattlePassReward(level: 50, name: '레전드 칭호', description: '최고 레벨 칭호', type: 'title', value: '레전드', isPremium: true),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('배틀패스')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Level progress header
          _LevelHeader(battlePass: battlePass, colors: colors),
          const SizedBox(height: 24),

          // Premium upgrade button (if not premium)
          if (!battlePass.hasPremium) ...[
            _PremiumBanner(colors: colors),
            const SizedBox(height: 24),
          ],

          // Reward track
          Text(
            '보상 트랙',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...battlePass.rewards.map((reward) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _RewardCard(
                  reward: reward,
                  currentLevel: battlePass.currentLevel,
                  hasPremium: battlePass.hasPremium,
                  claimed: battlePass.claimedFree.contains(reward.level) ||
                      battlePass.claimedPremium.contains(reward.level),
                  colors: colors,
                ),
              )),
        ],
      ),
    );
  }
}

class _LevelHeader extends StatelessWidget {
  final BattlePass battlePass;
  final AppColors colors;

  const _LevelHeader({required this.battlePass, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colors.primary.withOpacity(0.15),
            colors.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            'Lv.${battlePass.currentLevel}',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${battlePass.currentXP} / ${battlePass.xpPerLevel} XP',
                style: TextStyle(
                  fontSize: 14,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: battlePass.levelProgress,
              minHeight: 10,
              backgroundColor: colors.gridLine.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation(colors.primary),
            ),
          ),
          if (battlePass.hasPremium) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'PREMIUM',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.amber,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PremiumBanner extends StatelessWidget {
  final AppColors colors;

  const _PremiumBanner({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade700, Colors.amber.shade400],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '프리미엄 업그레이드',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '프리미엄 보상을 잠금 해제하세요',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
        ],
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  final BattlePassReward reward;
  final int currentLevel;
  final bool hasPremium;
  final bool claimed;
  final AppColors colors;

  const _RewardCard({
    required this.reward,
    required this.currentLevel,
    required this.hasPremium,
    required this.claimed,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = currentLevel >= reward.level;
    final canClaim = unlocked && !claimed && (!reward.isPremium || hasPremium);
    final isLocked = reward.isPremium && !hasPremium;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: claimed
            ? colors.cardBackground.withOpacity(0.6)
            : colors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: canClaim
              ? colors.primary
              : reward.isPremium
                  ? Colors.amber.withOpacity(0.3)
                  : colors.gridLine.withOpacity(0.3),
          width: canClaim ? 2 : 0.5,
        ),
      ),
      child: Row(
        children: [
          // Level badge
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: unlocked
                  ? colors.primary.withOpacity(0.15)
                  : colors.gridLine.withOpacity(0.2),
            ),
            child: Center(
              child: Text(
                '${reward.level}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: unlocked ? colors.primary : colors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Reward info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      reward.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: claimed
                            ? colors.textSecondary
                            : colors.textPrimary,
                        decoration:
                            claimed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (reward.isPremium) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'P',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.amber,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  reward.description,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Status
          if (claimed)
            Icon(Icons.check_circle, color: Colors.green, size: 24)
          else if (isLocked)
            Icon(Icons.lock, color: Colors.amber.withOpacity(0.5), size: 24)
          else if (!unlocked)
            Icon(Icons.lock_outline,
                color: colors.textSecondary.withOpacity(0.5), size: 24),
        ],
      ),
    );
  }
}
