/// Complete Screen
///
/// Shown after a successful game completion. Displays score, time,
/// mistakes, XP earned, and provides share / new game / main buttons.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/game_constants.dart';
import '../../core/models/user_xp.dart';
import '../../core/providers/storage_provider.dart';
import '../../core/services/puzzle_share_service.dart';
import '../../core/services/xp_service.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/confetti_overlay.dart';

class CompleteScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> result;

  const CompleteScreen({super.key, required this.result});

  @override
  ConsumerState<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends ConsumerState<CompleteScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  bool _xpApplied = false;
  XpGainResult? _xpResult;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _animController.forward();

    // Apply XP after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyXP();
    });
  }

  void _applyXP() {
    if (_xpApplied) return;
    _xpApplied = true;

    final storage = ref.read(storageServiceProvider);
    final earnedXP = widget.result['earnedXP'] as int? ?? 0;

    if (earnedXP > 0) {
      final currentXp = storage.loadUserXP();
      final result = currentXp.addXP(earnedXP);
      final updatedXp = currentXp.copyWith(totalXP: result.totalXP);
      storage.saveUserXP(updatedXp);

      setState(() {
        _xpResult = result;
      });
    }
  }

  Future<void> _handleShare() async {
    final givenData = widget.result['given'];
    if (givenData == null) return;

    final given = givenData as List<List<bool>>;
    final boardSize = widget.result['boardSize'] as int? ?? 9;
    final difficulty = widget.result['difficulty'] as String? ?? 'normal';
    final mode = widget.result['mode'] as String? ?? 'classic';
    final variant = widget.result['variant'] as String? ?? 'standard';
    final time = widget.result['time'] as int? ?? 0;
    final mistakes = widget.result['mistakes'] as int? ?? 0;

    const shareService = PuzzleShareService();
    final text = shareService.generateShareText(
      givenGrid: given,
      boardSize: boardSize,
      difficulty: difficulty,
      mode: mode,
      variant: variant,
      timeSeconds: time,
      mistakes: mistakes,
    );

    final shareResult = await shareService.shareResult(text);

    if (mounted) {
      if (shareResult == ShareResultType.copied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('클립보드에 복사되었습니다')),
        );
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    final score = widget.result['score'] as int? ?? 0;
    final time = widget.result['time'] as int? ?? 0;
    final mistakes = widget.result['mistakes'] as int? ?? 0;
    final difficulty = widget.result['difficulty'] as String? ?? 'normal';
    final variant = widget.result['variant'] as String? ?? 'standard';
    final earnedXP = widget.result['earnedXP'] as int? ?? 0;

    final diffLabel = kDifficultyLabels[difficulty] ?? difficulty;
    final variantLabel = variant != 'standard' ? kVariantLabels[variant] : null;
    final timeStr = _formatTime(time);

    return Scaffold(
      backgroundColor: colors.bgMain,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 48),

                  // Celebration icon
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.completeGradientStart,
                        colors.completeGradientEnd,
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    size: 52,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              FadeTransition(
                opacity: _fadeAnim,
                child: Text(
                  '축하합니다!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              FadeTransition(
                opacity: _fadeAnim,
                child: Text(
                  '$diffLabel${variantLabel != null ? ' ($variantLabel)' : ''} 클리어',
                  style: TextStyle(
                    fontSize: 15,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Stats cards
              FadeTransition(
                opacity: _fadeAnim,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.gridLine, width: 0.5),
                  ),
                  child: Column(
                    children: [
                      _StatRow(
                        icon: Icons.star_rounded,
                        iconColor: Colors.amber,
                        label: '점수',
                        value: '$score',
                        colors: colors,
                      ),
                      const Divider(height: 24),
                      _StatRow(
                        icon: Icons.timer_rounded,
                        iconColor: colors.primary,
                        label: '시간',
                        value: timeStr,
                        colors: colors,
                      ),
                      const Divider(height: 24),
                      _StatRow(
                        icon: Icons.close_rounded,
                        iconColor: mistakes > 0 ? colors.cellError : Colors.green,
                        label: '실수',
                        value: '$mistakes',
                        colors: colors,
                      ),
                      const Divider(height: 24),
                      _StatRow(
                        icon: Icons.trending_up_rounded,
                        iconColor: Colors.purple,
                        label: '획득 XP',
                        value: '+$earnedXP',
                        valueColor: Colors.purple,
                        colors: colors,
                      ),
                    ],
                  ),
                ),
              ),

              // Level up notification
              if (_xpResult != null && _xpResult!.leveledUp) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.primary.withOpacity(0.15),
                        colors.primaryLight.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.primary.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_upward_rounded, color: colors.primary, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        '레벨 업! Lv.${_xpResult!.oldLevel} -> Lv.${_xpResult!.level}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Share button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _handleShare,
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('결과 공유'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.textPrimary,
                    side: BorderSide(color: colors.gridLine),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // New game button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context.pushReplacement('/mode-select'),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('새 게임'),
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
                ),
              ),
              const SizedBox(height: 12),

              // Main menu button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => context.go('/'),
                  child: Text(
                    '메인으로',
                    style: TextStyle(
                      fontSize: 15,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),

            // Confetti overlay
            Positioned.fill(
              child: IgnorePointer(
                child: ConfettiOverlay(trigger: true),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTime(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

// ---------------------------------------------------------------------------
// Stat Row
// ---------------------------------------------------------------------------

class _StatRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color? valueColor;
  final AppColors colors;

  const _StatRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.valueColor,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: iconColor),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: colors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: valueColor ?? colors.textPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
