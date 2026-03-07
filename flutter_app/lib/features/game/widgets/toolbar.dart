import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Toolbar widget with 6 action buttons for game interaction.
///
/// Buttons: Undo, Erase, Notes (toggle), Marking (toggle), Hint (with badge),
/// Auto Notes.
///
/// Pure UI component with callbacks for each action.
class ToolbarWidget extends StatelessWidget {
  /// Whether the undo action is available.
  final bool canUndo;

  /// Whether note mode is currently active.
  final bool isNoteMode;

  /// Whether marking mode is currently active.
  final bool isMarkingMode;

  /// Number of remaining hints (shown as badge).
  final int hintCount;

  /// Callback: undo last action.
  final VoidCallback? onUndo;

  /// Callback: erase selected cell.
  final VoidCallback? onErase;

  /// Callback: toggle note mode.
  final VoidCallback? onToggleNote;

  /// Callback: toggle marking mode.
  final VoidCallback? onToggleMarking;

  /// Callback: use hint.
  final VoidCallback? onHint;

  /// Callback: auto-fill notes.
  final VoidCallback? onAutoNotes;

  const ToolbarWidget({
    super.key,
    this.canUndo = false,
    this.isNoteMode = false,
    this.isMarkingMode = false,
    this.hintCount = 0,
    this.onUndo,
    this.onErase,
    this.onToggleNote,
    this.onToggleMarking,
    this.onHint,
    this.onAutoNotes,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ToolButton(
          icon: Icons.undo_rounded,
          label: '실행취소',
          isEnabled: canUndo,
          isActive: false,
          colors: colors,
          onTap: canUndo ? onUndo : null,
        ),
        _ToolButton(
          icon: Icons.backspace_outlined,
          label: '지우기',
          isEnabled: true,
          isActive: false,
          colors: colors,
          onTap: onErase,
        ),
        _ToolButton(
          icon: Icons.edit_outlined,
          label: '메모',
          isEnabled: true,
          isActive: isNoteMode,
          statusText: isNoteMode ? 'ON' : 'OFF',
          colors: colors,
          onTap: onToggleNote,
        ),
        _ToolButton(
          icon: Icons.palette_outlined,
          label: '마킹',
          isEnabled: true,
          isActive: isMarkingMode,
          colors: colors,
          onTap: onToggleMarking,
        ),
        _ToolButton(
          icon: Icons.lightbulb_outlined,
          label: '힌트',
          isEnabled: hintCount > 0,
          isActive: false,
          badgeCount: hintCount,
          colors: colors,
          onTap: hintCount > 0 ? onHint : null,
        ),
        _ToolButton(
          icon: Icons.auto_fix_high,
          label: '자동메모',
          isEnabled: true,
          isActive: false,
          colors: colors,
          onTap: onAutoNotes,
        ),
      ],
    );
  }
}

/// Individual toolbar button with icon, label, optional status text, and badge.
class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isEnabled;
  final bool isActive;
  final String? statusText;
  final int? badgeCount;
  final AppColors colors;
  final VoidCallback? onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.isEnabled,
    required this.isActive,
    this.statusText,
    this.badgeCount,
    required this.colors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isActive
        ? colors.primary
        : isEnabled
            ? colors.textPrimary
            : colors.textSecondary.withOpacity(0.5);

    final labelColor = isActive
        ? colors.primary
        : isEnabled
            ? colors.textSecondary
            : colors.textSecondary.withOpacity(0.5);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? colors.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon with optional badge
            SizedBox(
              width: 32,
              height: 28,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: Icon(icon, size: 24, color: iconColor),
                  ),
                  // Badge for hint count
                  if (badgeCount != null && badgeCount! > 0)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$badgeCount',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: colors.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            // Label
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: labelColor,
              ),
            ),
            // Status text (ON/OFF for notes)
            if (statusText != null)
              Text(
                statusText!,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: isActive ? colors.primary : colors.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
