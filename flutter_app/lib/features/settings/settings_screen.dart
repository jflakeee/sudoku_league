/// Settings Screen
///
/// ConsumerWidget connected to SettingsNotifier.
/// Provides toggles for all game/UI settings, theme selection,
/// dark mode (auto/light/dark), language selection, and stats reset.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../core/providers/settings_notifier.dart';
import '../../core/providers/stats_notifier.dart';
import '../../core/theme/theme_constants.dart';

// ---------------------------------------------------------------------------
// Theme swatch color map (light-mode primary per theme key)
// ---------------------------------------------------------------------------

const Map<String, Color> _themeSwatchColors = {
  'default': Color(0xFF4A90D9),
  'ocean': Color(0xFF0097A7),
  'forest': Color(0xFF43A047),
  'sunset': Color(0xFFFF6D00),
  'lavender': Color(0xFF7E57C2),
  'rose': Color(0xFFE91E63),
};

const Map<String, String> _themeSwatchLabels = {
  'default': '기본',
  'ocean': '오션',
  'forest': '포레스트',
  'sunset': '선셋',
  'lavender': '라벤더',
  'rose': '로즈',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final darkModeSetting = ref.watch(darkModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        children: [
          // ----- Game settings -----
          _SectionHeader(title: '게임'),
          _SettingToggle(
            icon: Icons.volume_up,
            title: '사운드',
            subtitle: '효과음 켜기/끄기',
            value: settings.sound,
            onChanged: (_) => notifier.toggleSound(),
          ),
          if (settings.sound)
            _VolumeSlider(
              value: settings.volume,
              onChanged: (v) => notifier.setVolume(v),
            ),
          _SettingToggle(
            icon: Icons.vibration,
            title: '진동',
            subtitle: '터치 시 진동 피드백',
            value: settings.vibration,
            onChanged: (_) => notifier.toggleVibration(),
          ),
          _SettingToggle(
            icon: Icons.timer,
            title: '타이머',
            subtitle: '게임 중 타이머 표시',
            value: settings.timer,
            onChanged: (_) => notifier.toggleTimer(),
          ),
          _SettingToggle(
            icon: Icons.auto_awesome,
            title: '점수 애니메이션',
            subtitle: '점수 획득 시 플로팅 애니메이션',
            value: settings.scoreAnimation,
            onChanged: (_) => notifier.toggleScoreAnimation(),
          ),
          _SettingToggle(
            icon: Icons.message_outlined,
            title: '완료 통계 메시지',
            subtitle: '게임 완료 후 통계 요약 표시',
            value: settings.statsMessage,
            onChanged: (_) => notifier.toggleStatsMessage(),
          ),
          _SettingToggle(
            icon: Icons.lightbulb_outline,
            title: '스마트 힌트',
            subtitle: '고급 힌트 전략 사용',
            value: settings.smartHints,
            onChanged: (_) => notifier.toggleSmartHints(),
          ),
          _SettingToggle(
            icon: Icons.dialpad,
            title: '숫자 우선 입력',
            subtitle: '숫자를 먼저 선택 후 셀 탭',
            value: settings.numberFirst,
            onChanged: (_) => notifier.toggleNumberFirst(),
          ),
          _SettingToggle(
            icon: Icons.lock_outline,
            title: '자동 잠금',
            subtitle: '모두 배치된 숫자 자동 잠금',
            value: settings.autoLock,
            onChanged: (_) => notifier.toggleAutoLock(),
          ),
          _SettingToggle(
            icon: Icons.error_outline,
            title: '실수 자동 표시',
            subtitle: '입력 시 즉시 오류 표시',
            value: settings.autoCheckMistakes,
            onChanged: (_) => notifier.toggleAutoCheckMistakes(),
          ),
          _SettingToggle(
            icon: Icons.heart_broken,
            title: '3회 실수 제한',
            subtitle: '실수 3회 시 게임 오버',
            value: settings.mistakeLimit,
            onChanged: (_) => notifier.toggleMistakeLimit(),
          ),

          // ----- UI settings -----
          _SectionHeader(title: 'UI'),
          _DarkModeSelector(
            currentMode: darkModeSetting,
            onChanged: (mode) {
              // Update the app-level dark mode provider (auto/light/dark)
              ref.read(darkModeProvider.notifier).state = mode;
              // Also sync the bool flag in settings for persistence
              final shouldBeDark = mode == 'dark';
              if (settings.darkMode != shouldBeDark) {
                notifier.toggleDarkMode();
              }
            },
          ),
          _ThemePicker(
            currentTheme: settings.theme,
            onThemeSelected: (theme) {
              notifier.setTheme(theme);
              ref.read(themeNameProvider.notifier).state = theme;
            },
          ),
          _SettingToggle(
            icon: Icons.animation,
            title: '애니메이션 효과',
            subtitle: 'UI 전환 및 셀 애니메이션',
            value: settings.animations,
            onChanged: (_) => notifier.toggleAnimations(),
          ),
          _SettingToggle(
            icon: Icons.contrast,
            title: '고대비',
            subtitle: '시각적 대비 강화',
            value: settings.highContrast,
            onChanged: (_) => notifier.toggleHighContrast(),
          ),

          // ----- Accessibility settings (P2-06) -----
          _SectionHeader(title: '접근성'),
          _SettingToggle(
            icon: Icons.palette_outlined,
            title: '색맹 모드',
            subtitle: '색상 대신 패턴/기호 사용',
            value: settings.colorBlindMode,
            onChanged: (_) => notifier.update(
              settings.copyWith(colorBlindMode: !settings.colorBlindMode),
            ),
          ),
          _SettingToggle(
            icon: Icons.text_increase,
            title: '큰 글씨',
            subtitle: '텍스트 크기 확대',
            value: settings.largeText,
            onChanged: (_) => notifier.update(
              settings.copyWith(largeText: !settings.largeText),
            ),
          ),

          // ----- Notification settings (P2-07) -----
          _SectionHeader(title: '알림'),
          _SettingToggle(
            icon: Icons.notifications_outlined,
            title: '일일 도전 알림',
            subtitle: '매일 오전에 도전 리마인더',
            value: settings.dailyNotification,
            onChanged: (_) => notifier.update(
              settings.copyWith(dailyNotification: !settings.dailyNotification),
            ),
          ),
          _SettingToggle(
            icon: Icons.local_fire_department_outlined,
            title: '연속 기록 알림',
            subtitle: '연속 기록 유지를 위한 저녁 리마인더',
            value: settings.streakNotification,
            onChanged: (_) => notifier.update(
              settings.copyWith(streakNotification: !settings.streakNotification),
            ),
          ),

          // ----- Other settings -----
          _SectionHeader(title: '기타'),
          _LanguageSelector(
            currentLocale: settings.locale,
            onChanged: (locale) {
              notifier.setLocale(locale);
              ref.read(localeProvider.notifier).state = Locale(locale);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text('통계 초기화',
                style: TextStyle(color: Colors.red)),
            subtitle:
                const Text('모든 통계와 기록을 삭제합니다', style: TextStyle(fontSize: 12)),
            onTap: () => _showResetConfirmDialog(context, ref),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _showResetConfirmDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('통계 초기화'),
        content: const Text(
          '모든 게임 통계가 초기화됩니다.\n이 작업은 되돌릴 수 없습니다.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              ref.read(statsProvider.notifier).resetAll();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('통계가 초기화되었습니다.')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('초기화'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section header
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Setting toggle (SwitchListTile wrapper)
// ---------------------------------------------------------------------------

class _SettingToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 15)),
      subtitle: Text(subtitle,
          style: TextStyle(
              fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color)),
      value: value,
      onChanged: onChanged,
      dense: true,
    );
  }
}

// ---------------------------------------------------------------------------
// Volume slider
// ---------------------------------------------------------------------------

class _VolumeSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _VolumeSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const SizedBox(width: 40),
          const Icon(Icons.volume_down, size: 18),
          Expanded(
            child: Slider(
              value: value.toDouble(),
              min: 0,
              max: 100,
              divisions: 20,
              label: '$value',
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
          const Icon(Icons.volume_up, size: 18),
          SizedBox(
            width: 36,
            child: Text('$value', textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dark mode selector (auto / light / dark)
// ---------------------------------------------------------------------------

class _DarkModeSelector extends StatelessWidget {
  final String currentMode;
  final ValueChanged<String> onChanged;

  const _DarkModeSelector({
    required this.currentMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        currentMode == 'dark'
            ? Icons.dark_mode
            : currentMode == 'light'
                ? Icons.light_mode
                : Icons.brightness_auto,
        size: 22,
      ),
      title: const Text('다크 모드', style: TextStyle(fontSize: 15)),
      trailing: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'auto', label: Text('자동', style: TextStyle(fontSize: 11))),
          ButtonSegment(value: 'light', label: Text('라이트', style: TextStyle(fontSize: 11))),
          ButtonSegment(value: 'dark', label: Text('다크', style: TextStyle(fontSize: 11))),
        ],
        selected: {currentMode},
        onSelectionChanged: (s) => onChanged(s.first),
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Theme picker (6 color swatches)
// ---------------------------------------------------------------------------

class _ThemePicker extends StatelessWidget {
  final String currentTheme;
  final ValueChanged<String> onThemeSelected;

  const _ThemePicker({
    required this.currentTheme,
    required this.onThemeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.palette, size: 22),
      title: const Text('테마', style: TextStyle(fontSize: 15)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          spacing: 10,
          runSpacing: 8,
          children: themeNames.map((name) {
            final color = _themeSwatchColors[name] ?? Colors.blue;
            final isSelected = name == currentTheme;
            return GestureDetector(
              onTap: () => onThemeSelected(name),
              child: Tooltip(
                message: _themeSwatchLabels[name] ?? name,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(
                            color: Theme.of(context).colorScheme.onSurface,
                            width: 3)
                        : Border.all(color: Colors.transparent, width: 3),
                    boxShadow: isSelected
                        ? [BoxShadow(color: color.withAlpha(100), blurRadius: 8)]
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 20)
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Language selector
// ---------------------------------------------------------------------------

class _LanguageSelector extends StatelessWidget {
  final String currentLocale;
  final ValueChanged<String> onChanged;

  const _LanguageSelector({
    required this.currentLocale,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.language, size: 22),
      title: const Text('언어', style: TextStyle(fontSize: 15)),
      trailing: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'ko', label: Text('한국어', style: TextStyle(fontSize: 12))),
          ButtonSegment(value: 'en', label: Text('English', style: TextStyle(fontSize: 12))),
        ],
        selected: {currentLocale},
        onSelectionChanged: (s) => onChanged(s.first),
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
