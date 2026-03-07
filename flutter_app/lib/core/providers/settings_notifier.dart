/// Settings Notifier
///
/// Manages user-configurable settings with SharedPreferences persistence.
/// Each setting is stored as an individual key for efficient partial updates.
/// Mirrors the web app's storage.js settings structure.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/game_constants.dart';
import '../models/settings.dart';

// ---------------------------------------------------------------------------
// SharedPreferences key prefix
// ---------------------------------------------------------------------------

const String _prefix = 'sudoku_settings_';

// ---------------------------------------------------------------------------
// Settings Notifier
// ---------------------------------------------------------------------------

/// StateNotifier that manages the [Settings] model with
/// SharedPreferences-backed persistence.
///
/// Settings are loaded once at startup and written back on every change.
class SettingsNotifier extends StateNotifier<Settings> {
  final SharedPreferences _prefs;

  SettingsNotifier(this._prefs) : super(const Settings()) {
    _loadFromPrefs();
  }

  // -------------------------------------------------------------------------
  // Load / save
  // -------------------------------------------------------------------------

  /// Load all settings from SharedPreferences.
  void _loadFromPrefs() {
    state = Settings(
      sound: _prefs.getBool('${_prefix}sound') ?? true,
      volume: _prefs.getInt('${_prefix}volume') ?? 50,
      vibration: _prefs.getBool('${_prefix}vibration') ?? true,
      autoLock: _prefs.getBool('${_prefix}autoLock') ?? false,
      timer: _prefs.getBool('${_prefix}timer') ?? true,
      scoreAnimation: _prefs.getBool('${_prefix}scoreAnimation') ?? true,
      statsMessage: _prefs.getBool('${_prefix}statsMessage') ?? true,
      smartHints: _prefs.getBool('${_prefix}smartHints') ?? true,
      numberFirst: _prefs.getBool('${_prefix}numberFirst') ?? false,
      mistakeLimit: _prefs.getBool('${_prefix}mistakeLimit') ?? true,
      darkMode: _prefs.getBool('${_prefix}darkMode') ?? false,
      theme: _prefs.getString('${_prefix}theme') ?? 'default',
      autoCheckMistakes:
          _prefs.getBool('${_prefix}autoCheckMistakes') ?? false,
      animations: _prefs.getBool('${_prefix}animations') ?? true,
      locale: _prefs.getString('${_prefix}locale') ?? kDefaultLocale,
      highContrast: _prefs.getBool('${_prefix}highContrast') ?? false,
      colorBlindMode: _prefs.getBool('${_prefix}colorBlindMode') ?? false,
      largeText: _prefs.getBool('${_prefix}largeText') ?? false,
      dailyNotification: _prefs.getBool('${_prefix}dailyNotification') ?? false,
      streakNotification: _prefs.getBool('${_prefix}streakNotification') ?? false,
    );
  }

  /// Persist the full settings map.
  Future<void> _persist() async {
    await _prefs.setBool('${_prefix}sound', state.sound);
    await _prefs.setInt('${_prefix}volume', state.volume);
    await _prefs.setBool('${_prefix}vibration', state.vibration);
    await _prefs.setBool('${_prefix}autoLock', state.autoLock);
    await _prefs.setBool('${_prefix}timer', state.timer);
    await _prefs.setBool('${_prefix}scoreAnimation', state.scoreAnimation);
    await _prefs.setBool('${_prefix}statsMessage', state.statsMessage);
    await _prefs.setBool('${_prefix}smartHints', state.smartHints);
    await _prefs.setBool('${_prefix}numberFirst', state.numberFirst);
    await _prefs.setBool('${_prefix}mistakeLimit', state.mistakeLimit);
    await _prefs.setBool('${_prefix}darkMode', state.darkMode);
    await _prefs.setString('${_prefix}theme', state.theme);
    await _prefs.setBool(
        '${_prefix}autoCheckMistakes', state.autoCheckMistakes);
    await _prefs.setBool('${_prefix}animations', state.animations);
    await _prefs.setString('${_prefix}locale', state.locale);
    await _prefs.setBool('${_prefix}highContrast', state.highContrast);
    await _prefs.setBool('${_prefix}colorBlindMode', state.colorBlindMode);
    await _prefs.setBool('${_prefix}largeText', state.largeText);
    await _prefs.setBool('${_prefix}dailyNotification', state.dailyNotification);
    await _prefs.setBool('${_prefix}streakNotification', state.streakNotification);
  }

  // -------------------------------------------------------------------------
  // Individual setting mutators
  // -------------------------------------------------------------------------

  /// Toggle sound on/off.
  Future<void> toggleSound() async {
    state = state.copyWith(sound: !state.sound);
    await _persist();
  }

  /// Set sound volume (0-100).
  Future<void> setVolume(int volume) async {
    state = state.copyWith(volume: volume.clamp(0, 100));
    await _persist();
  }

  /// Toggle haptic vibration.
  Future<void> toggleVibration() async {
    state = state.copyWith(vibration: !state.vibration);
    await _persist();
  }

  /// Toggle auto-lock of completed digits on number pad.
  Future<void> toggleAutoLock() async {
    state = state.copyWith(autoLock: !state.autoLock);
    await _persist();
  }

  /// Toggle timer display.
  Future<void> toggleTimer() async {
    state = state.copyWith(timer: !state.timer);
    await _persist();
  }

  /// Toggle score animation.
  Future<void> toggleScoreAnimation() async {
    state = state.copyWith(scoreAnimation: !state.scoreAnimation);
    await _persist();
  }

  /// Toggle stats message after game completion.
  Future<void> toggleStatsMessage() async {
    state = state.copyWith(statsMessage: !state.statsMessage);
    await _persist();
  }

  /// Toggle smart hints.
  Future<void> toggleSmartHints() async {
    state = state.copyWith(smartHints: !state.smartHints);
    await _persist();
  }

  /// Toggle number-first input mode.
  Future<void> toggleNumberFirst() async {
    state = state.copyWith(numberFirst: !state.numberFirst);
    await _persist();
  }

  /// Toggle 3-mistake limit.
  Future<void> toggleMistakeLimit() async {
    state = state.copyWith(mistakeLimit: !state.mistakeLimit);
    await _persist();
  }

  /// Toggle dark mode.
  Future<void> toggleDarkMode() async {
    state = state.copyWith(darkMode: !state.darkMode);
    await _persist();
  }

  /// Set theme by key (e.g. 'default', 'ocean', 'forest', ...).
  Future<void> setTheme(String theme) async {
    state = state.copyWith(theme: theme);
    await _persist();
  }

  /// Toggle auto-check mistakes on input.
  Future<void> toggleAutoCheckMistakes() async {
    state = state.copyWith(autoCheckMistakes: !state.autoCheckMistakes);
    await _persist();
  }

  /// Toggle UI animations.
  Future<void> toggleAnimations() async {
    state = state.copyWith(animations: !state.animations);
    await _persist();
  }

  /// Set locale ('ko' or 'en').
  Future<void> setLocale(String locale) async {
    state = state.copyWith(locale: locale);
    await _persist();
  }

  /// Toggle high contrast mode.
  Future<void> toggleHighContrast() async {
    state = state.copyWith(highContrast: !state.highContrast);
    await _persist();
  }

  /// Update settings with a modified copy.
  Future<void> update(Settings newSettings) async {
    state = newSettings;
    await _persist();
  }

  /// Replace all settings at once (e.g. from import).
  Future<void> replaceAll(Settings settings) async {
    state = settings;
    await _persist();
  }

  /// Reset all settings to defaults.
  Future<void> resetDefaults() async {
    state = const Settings();
    await _persist();
  }
}

// ---------------------------------------------------------------------------
// Riverpod Providers
// ---------------------------------------------------------------------------

/// Provider for SharedPreferences instance.
///
/// Must be overridden at startup:
/// ```dart
/// final prefs = await SharedPreferences.getInstance();
/// runApp(ProviderScope(
///   overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
///   child: ...,
/// ));
/// ```
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden at startup',
  );
});

/// Provider for user settings.
///
/// Usage:
/// ```dart
/// // Read a setting
/// final isDark = ref.watch(settingsProvider).darkMode;
///
/// // Change a setting
/// ref.read(settingsProvider.notifier).toggleDarkMode();
/// ```
final settingsProvider =
    StateNotifierProvider<SettingsNotifier, Settings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});
