/// XP and level system models.
///
/// Mirrors the web app's XP system from utils/xp.js.
/// Quadratic level growth: Level N requires sum of (k*50 + (k-1)*25) for k=2..N.
/// Max level: 99.

import 'dart:math';

/// XP multiplier constants applied cumulatively on game completion.
class XpMultipliers {
  /// Time-attack mode bonus.
  static const double timeAttackMode = 1.5;

  /// Non-standard variant bonus.
  static const double nonStandardVariant = 1.3;

  /// 12x12 board bonus.
  static const double largeBoardSize12 = 1.2;

  /// 16x16 board bonus.
  static const double largeBoardSize16 = 1.5;

  /// Perfect (0 mistakes) bonus.
  static const double perfectNoMistakes = 1.5;

  /// Faster than median time bonus.
  static const double speedBonus = 1.2;
}

/// Base XP awarded per difficulty.
///
/// Note: game_constants.dart has kBaseXP with slightly different values
/// (hard=60 vs 70). This class is the authoritative source for XP calculation.
class BaseXp {
  static const Map<String, int> values = {
    'easy': 20,
    'medium': 40,
    'normal': 40,
    'hard': 70,
    'expert': 100,
    'master': 150,
  };

  static const int defaultValue = 20;

  static int forDifficulty(String difficulty) =>
      values[difficulty] ?? defaultValue;
}

/// Median solve times by difficulty (seconds), used for speed bonus.
class MedianTimes {
  static const Map<String, int> values = {
    'easy': 300,
    'medium': 600,
    'normal': 600,
    'hard': 900,
    'expert': 1200,
    'master': 1800,
  };

  static const int defaultValue = 600;

  static int forDifficulty(String difficulty) =>
      values[difficulty] ?? defaultValue;
}

/// User XP and level data.
class UserXp {
  /// Total accumulated XP.
  final int totalXP;

  const UserXp({this.totalXP = 0});

  /// Current level (1-99).
  int get level => getLevelFromXP(totalXP).level;

  /// Level info breakdown.
  LevelInfo get levelInfo => getLevelFromXP(totalXP);

  UserXp copyWith({int? totalXP}) {
    return UserXp(totalXP: totalXP ?? this.totalXP);
  }

  /// Add XP and return the result with level-up info.
  XpGainResult addXP(int earned) {
    final oldLevel = level;
    final newTotalXP = totalXP + earned;
    final newInfo = getLevelFromXP(newTotalXP);

    return XpGainResult(
      totalXP: newTotalXP,
      level: newInfo.level,
      leveledUp: newInfo.level > oldLevel,
      oldLevel: oldLevel,
      earnedXP: earned,
    );
  }

  Map<String, dynamic> toJson() => {'totalXP': totalXP};

  factory UserXp.fromJson(Map<String, dynamic> json) {
    return UserXp(totalXP: json['totalXP'] as int? ?? 0);
  }

  @override
  String toString() => 'UserXp(totalXP=$totalXP, level=$level)';
}

/// Result of gaining XP.
class XpGainResult {
  final int totalXP;
  final int level;
  final bool leveledUp;
  final int oldLevel;
  final int earnedXP;

  const XpGainResult({
    required this.totalXP,
    required this.level,
    required this.leveledUp,
    required this.oldLevel,
    required this.earnedXP,
  });

  @override
  String toString() =>
      'XpGainResult(earned=$earnedXP, level=$level, leveledUp=$leveledUp)';
}

/// Level info derived from total XP.
class LevelInfo {
  /// Current level (1-99).
  final int level;

  /// XP earned within the current level.
  final int currentXP;

  /// XP needed to reach the next level (from current level boundary).
  final int nextLevelXP;

  /// Progress towards next level (0.0 - 1.0).
  final double progress;

  const LevelInfo({
    required this.level,
    required this.currentXP,
    required this.nextLevelXP,
    required this.progress,
  });

  @override
  String toString() =>
      'LevelInfo(level=$level, progress=${(progress * 100).toStringAsFixed(1)}%)';
}

// ---------------------------------------------------------------------------
// Level table (pre-computed, matches web app)
// ---------------------------------------------------------------------------

/// Cumulative XP thresholds. _levelTable[i] = XP needed for level i.
final List<int> _levelTable = _buildLevelTable();

List<int> _buildLevelTable() {
  final table = <int>[0, 0]; // Index 0 = placeholder, index 1 = level 1 (0 XP)
  int cumulative = 0;
  for (int n = 2; n <= 99; n++) {
    final increment = n * 50 + (n - 1) * 25;
    cumulative += increment;
    table.add(cumulative);
  }
  return table;
}

/// Get the cumulative XP required to reach a given level.
int getXPForLevel(int level) {
  if (level <= 1) return 0;
  if (level >= 99) return _levelTable[99];
  return _levelTable[level];
}

/// Derive level info from a total XP value.
LevelInfo getLevelFromXP(int xp) {
  int level = 1;
  for (int i = 2; i <= 99; i++) {
    if (xp >= _levelTable[i]) {
      level = i;
    } else {
      break;
    }
  }

  final currentLevelXP = _levelTable[level];
  final nextLevelXP = level < 99 ? _levelTable[level + 1] : _levelTable[99];
  final xpIntoLevel = xp - currentLevelXP;
  final xpForNextLevel = nextLevelXP - currentLevelXP;
  final progress =
      xpForNextLevel > 0 ? min(xpIntoLevel / xpForNextLevel, 1.0) : 1.0;

  return LevelInfo(
    level: level,
    currentXP: xpIntoLevel,
    nextLevelXP: xpForNextLevel,
    progress: progress,
  );
}

/// Calculate XP earned for a completed game.
int calculateGameXP({
  required String difficulty,
  required String mode,
  required String variant,
  required int boardSize,
  required int mistakes,
  required int timeSeconds,
}) {
  final baseXP = BaseXp.forDifficulty(difficulty);
  double multiplier = 1.0;

  // Mode multiplier
  if (mode == 'timeAttack') {
    multiplier *= XpMultipliers.timeAttackMode;
  }

  // Variant bonus
  if (variant != 'standard') {
    multiplier *= XpMultipliers.nonStandardVariant;
  }

  // Board size bonus
  if (boardSize == 12) {
    multiplier *= XpMultipliers.largeBoardSize12;
  } else if (boardSize == 16) {
    multiplier *= XpMultipliers.largeBoardSize16;
  }

  // Perfect bonus
  if (mistakes == 0) {
    multiplier *= XpMultipliers.perfectNoMistakes;
  }

  // Speed bonus
  final median = MedianTimes.forDifficulty(difficulty);
  if (timeSeconds > 0 && timeSeconds < median) {
    multiplier *= XpMultipliers.speedBonus;
  }

  return (baseXP * multiplier).round();
}
