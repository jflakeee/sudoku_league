/// User settings model.
///
/// Mirrors the web app's settings from storage.js getDefaultSettings().

/// Available app themes.
enum AppTheme {
  defaultTheme,
  ocean,
  forest,
  sunset,
  lavender,
  rose,
}

/// User-configurable settings.
class Settings {
  /// Whether sound effects are enabled.
  final bool sound;

  /// Sound volume (0-100).
  final int volume;

  /// Whether haptic feedback is enabled.
  final bool vibration;

  /// Whether completed digits are auto-locked on the number pad.
  final bool autoLock;

  /// Whether the game timer is displayed.
  final bool timer;

  /// Whether score animation (floating +points) is shown.
  final bool scoreAnimation;

  /// Whether stats summary is shown after game completion.
  final bool statsMessage;

  /// Whether smart hints (advanced hint strategies) are enabled.
  final bool smartHints;

  /// Whether "number first" input mode is active.
  final bool numberFirst;

  /// Whether the 3-mistake limit is enforced.
  final bool mistakeLimit;

  /// Whether dark mode is active.
  final bool darkMode;

  /// Selected theme identifier.
  final String theme;

  /// Whether mistakes are automatically highlighted as they are made.
  final bool autoCheckMistakes;

  /// Whether UI animations are enabled.
  final bool animations;

  /// Locale code ('ko' or 'en').
  final String locale;

  /// Whether high contrast mode is active.
  final bool highContrast;

  /// Whether color-blind mode is active (uses patterns/symbols).
  final bool colorBlindMode;

  /// Whether large text mode is active.
  final bool largeText;

  /// Whether daily challenge notifications are enabled.
  final bool dailyNotification;

  /// Whether streak reminder notifications are enabled.
  final bool streakNotification;

  const Settings({
    this.sound = true,
    this.volume = 50,
    this.vibration = true,
    this.autoLock = false,
    this.timer = true,
    this.scoreAnimation = true,
    this.statsMessage = true,
    this.smartHints = true,
    this.numberFirst = false,
    this.mistakeLimit = true,
    this.darkMode = false,
    this.theme = 'default',
    this.autoCheckMistakes = false,
    this.animations = true,
    this.locale = 'ko',
    this.highContrast = false,
    this.colorBlindMode = false,
    this.largeText = false,
    this.dailyNotification = false,
    this.streakNotification = false,
  });

  /// Default settings.
  factory Settings.defaults() => const Settings();

  Settings copyWith({
    bool? sound,
    int? volume,
    bool? vibration,
    bool? autoLock,
    bool? timer,
    bool? scoreAnimation,
    bool? statsMessage,
    bool? smartHints,
    bool? numberFirst,
    bool? mistakeLimit,
    bool? darkMode,
    String? theme,
    bool? autoCheckMistakes,
    bool? animations,
    String? locale,
    bool? highContrast,
    bool? colorBlindMode,
    bool? largeText,
    bool? dailyNotification,
    bool? streakNotification,
  }) {
    return Settings(
      sound: sound ?? this.sound,
      volume: volume ?? this.volume,
      vibration: vibration ?? this.vibration,
      autoLock: autoLock ?? this.autoLock,
      timer: timer ?? this.timer,
      scoreAnimation: scoreAnimation ?? this.scoreAnimation,
      statsMessage: statsMessage ?? this.statsMessage,
      smartHints: smartHints ?? this.smartHints,
      numberFirst: numberFirst ?? this.numberFirst,
      mistakeLimit: mistakeLimit ?? this.mistakeLimit,
      darkMode: darkMode ?? this.darkMode,
      theme: theme ?? this.theme,
      autoCheckMistakes: autoCheckMistakes ?? this.autoCheckMistakes,
      animations: animations ?? this.animations,
      locale: locale ?? this.locale,
      highContrast: highContrast ?? this.highContrast,
      colorBlindMode: colorBlindMode ?? this.colorBlindMode,
      largeText: largeText ?? this.largeText,
      dailyNotification: dailyNotification ?? this.dailyNotification,
      streakNotification: streakNotification ?? this.streakNotification,
    );
  }

  Map<String, dynamic> toJson() => {
        'sound': sound,
        'volume': volume,
        'vibration': vibration,
        'autoLock': autoLock,
        'timer': timer,
        'scoreAnimation': scoreAnimation,
        'statsMessage': statsMessage,
        'smartHints': smartHints,
        'numberFirst': numberFirst,
        'mistakeLimit': mistakeLimit,
        'darkMode': darkMode,
        'theme': theme,
        'autoCheckMistakes': autoCheckMistakes,
        'animations': animations,
        'locale': locale,
        'highContrast': highContrast,
        'colorBlindMode': colorBlindMode,
        'largeText': largeText,
        'dailyNotification': dailyNotification,
        'streakNotification': streakNotification,
      };

  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      sound: json['sound'] as bool? ?? true,
      volume: json['volume'] as int? ?? 50,
      vibration: json['vibration'] as bool? ?? true,
      autoLock: json['autoLock'] as bool? ?? false,
      timer: json['timer'] as bool? ?? true,
      scoreAnimation: json['scoreAnimation'] as bool? ?? true,
      statsMessage: json['statsMessage'] as bool? ?? true,
      smartHints: json['smartHints'] as bool? ?? true,
      numberFirst: json['numberFirst'] as bool? ?? false,
      mistakeLimit: json['mistakeLimit'] as bool? ?? true,
      darkMode: json['darkMode'] as bool? ?? false,
      theme: json['theme'] as String? ?? 'default',
      autoCheckMistakes: json['autoCheckMistakes'] as bool? ?? false,
      animations: json['animations'] as bool? ?? true,
      locale: json['locale'] as String? ?? 'ko',
      highContrast: json['highContrast'] as bool? ?? false,
      colorBlindMode: json['colorBlindMode'] as bool? ?? false,
      largeText: json['largeText'] as bool? ?? false,
      dailyNotification: json['dailyNotification'] as bool? ?? false,
      streakNotification: json['streakNotification'] as bool? ?? false,
    );
  }

  @override
  String toString() =>
      'Settings(sound=$sound, theme=$theme, locale=$locale)';
}
