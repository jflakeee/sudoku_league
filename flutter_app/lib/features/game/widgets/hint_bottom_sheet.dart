/// Hint Bottom Sheet Widget
///
/// Material BottomSheet that displays educational hint explanations.
/// Shows the strategy name (Korean as title, English as subtitle),
/// a detailed explanation, and a dismiss button.

import 'package:flutter/material.dart';

import '../../../core/models/hint_explanation.dart';
import '../../../core/services/hint_service.dart';
import '../../../core/theme/app_colors.dart';

/// Show a modal bottom sheet with the hint explanation.
///
/// Call this after a hint is used to educate the user about the strategy.
Future<void> showHintBottomSheet(
  BuildContext context,
  HintExplanation explanation,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => HintBottomSheet(explanation: explanation),
  );
}

/// Bottom sheet content for hint explanation.
class HintBottomSheet extends StatelessWidget {
  final HintExplanation explanation;

  const HintBottomSheet({super.key, required this.explanation});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final badgeColor = _getBadgeColor(explanation.strategy, colors);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: colors.textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Strategy badge + name
              Row(
                children: [
                  // Colored strategy badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: badgeColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lightbulb_rounded,
                          size: 16,
                          color: badgeColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          explanation.strategyNameKo,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: badgeColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // English strategy name as subtitle
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: Text(
                  explanation.strategyName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Divider
              Divider(
                color: colors.textSecondary.withOpacity(0.15),
                height: 1,
              ),

              const SizedBox(height: 16),

              // Explanation text
              Text(
                explanation.explanation,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: colors.textPrimary,
                ),
              ),

              // Target cell info
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.place_rounded,
                    size: 16,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${explanation.targetCell.row + 1}행 '
                    '${explanation.targetCell.col + 1}열 '
                    '= ${explanation.targetValue}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Dismiss button
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.surface,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('확인'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Get a badge color based on strategy difficulty level.
  Color _getBadgeColor(HintStrategy strategy, AppColors colors) {
    switch (strategy) {
      // Easy strategies — green-ish / primary
      case HintStrategy.lastInRow:
      case HintStrategy.lastInCol:
      case HintStrategy.lastInBlock:
      case HintStrategy.lastInVariantGroup:
        return const Color(0xFF4CAF50);

      // Medium strategies — blue / primary
      case HintStrategy.hiddenSingle:
      case HintStrategy.nakedSingle:
        return colors.primary;

      // Hard strategies — orange
      case HintStrategy.nakedPair:
      case HintStrategy.pointingPair:
        return const Color(0xFFFF9800);

      // Fallback — grey
      case HintStrategy.direct:
        return colors.textSecondary;
    }
  }
}
