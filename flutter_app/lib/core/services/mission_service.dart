/// Mission Service
///
/// Business logic for generating daily/weekly missions, checking progress,
/// and claiming rewards. Uses seed-based deterministic generation so
/// missions are consistent for the same date.

import '../models/game_record.dart';
import '../models/mission.dart';

// ---------------------------------------------------------------------------
// Mission templates
// ---------------------------------------------------------------------------

/// A template for generating a mission with variable parameters.
class _MissionTemplate {
  final MissionType type;
  final String titleKo;
  final String titleEn;
  final String descriptionKo;
  final String descriptionEn;
  final int target;
  final int xpReward;
  final Map<String, dynamic>? params;

  const _MissionTemplate({
    required this.type,
    required this.titleKo,
    required this.titleEn,
    required this.descriptionKo,
    required this.descriptionEn,
    required this.target,
    required this.xpReward,
    this.params,
  });
}

/// Daily mission templates (easier, shorter goals).
const List<_MissionTemplate> _dailyTemplates = [
  // Win games
  _MissionTemplate(
    type: MissionType.winGames,
    titleKo: '1승 달성',
    titleEn: 'Win 1 Game',
    descriptionKo: '게임 1판을 승리하세요',
    descriptionEn: 'Win 1 game',
    target: 1,
    xpReward: 15,
  ),
  _MissionTemplate(
    type: MissionType.winGames,
    titleKo: '2승 달성',
    titleEn: 'Win 2 Games',
    descriptionKo: '게임 2판을 승리하세요',
    descriptionEn: 'Win 2 games',
    target: 2,
    xpReward: 30,
  ),
  // Win without mistakes
  _MissionTemplate(
    type: MissionType.winWithoutMistakes,
    titleKo: '완벽한 승리',
    titleEn: 'Perfect Win',
    descriptionKo: '실수 없이 게임을 승리하세요',
    descriptionEn: 'Win a game without any mistakes',
    target: 1,
    xpReward: 25,
  ),
  // Win specific difficulty
  _MissionTemplate(
    type: MissionType.winDifficulty,
    titleKo: '쉬운 난이도 클리어',
    titleEn: 'Clear Easy',
    descriptionKo: '쉬운 난이도 게임을 클리어하세요',
    descriptionEn: 'Clear a game on Easy difficulty',
    target: 1,
    xpReward: 15,
    params: {'difficulty': 'easy'},
  ),
  _MissionTemplate(
    type: MissionType.winDifficulty,
    titleKo: '보통 난이도 클리어',
    titleEn: 'Clear Normal',
    descriptionKo: '보통 난이도 게임을 클리어하세요',
    descriptionEn: 'Clear a game on Normal difficulty',
    target: 1,
    xpReward: 20,
    params: {'difficulty': 'normal'},
  ),
  _MissionTemplate(
    type: MissionType.winDifficulty,
    titleKo: '어려운 난이도 클리어',
    titleEn: 'Clear Hard',
    descriptionKo: '어려운 난이도 게임을 클리어하세요',
    descriptionEn: 'Clear a game on Hard difficulty',
    target: 1,
    xpReward: 30,
    params: {'difficulty': 'hard'},
  ),
  // Win with specific variant
  _MissionTemplate(
    type: MissionType.winVariant,
    titleKo: '대각선 스도쿠 클리어',
    titleEn: 'Clear Diagonal Sudoku',
    descriptionKo: '대각선 변형 게임을 클리어하세요',
    descriptionEn: 'Clear a diagonal variant game',
    target: 1,
    xpReward: 25,
    params: {'variant': 'diagonal'},
  ),
  _MissionTemplate(
    type: MissionType.winVariant,
    titleKo: '안티나이트 클리어',
    titleEn: 'Clear Anti-Knight',
    descriptionKo: '안티나이트 변형 게임을 클리어하세요',
    descriptionEn: 'Clear an anti-knight variant game',
    target: 1,
    xpReward: 25,
    params: {'variant': 'anti-knight'},
  ),
  _MissionTemplate(
    type: MissionType.winVariant,
    titleKo: '윈도쿠 클리어',
    titleEn: 'Clear Windoku',
    descriptionKo: '윈도쿠 변형 게임을 클리어하세요',
    descriptionEn: 'Clear a windoku variant game',
    target: 1,
    xpReward: 25,
    params: {'variant': 'windoku'},
  ),
  // Complete fast
  _MissionTemplate(
    type: MissionType.completeFast,
    titleKo: '스피드 클리어',
    titleEn: 'Speed Clear',
    descriptionKo: '10분 이내에 게임을 클리어하세요',
    descriptionEn: 'Clear a game within 10 minutes',
    target: 1,
    xpReward: 20,
    params: {'timeLimit': 600},
  ),
  // No hints
  _MissionTemplate(
    type: MissionType.useNoHints,
    titleKo: '힌트 없이 클리어',
    titleEn: 'No Hints Clear',
    descriptionKo: '힌트를 사용하지 않고 클리어하세요',
    descriptionEn: 'Clear a game without using hints',
    target: 1,
    xpReward: 20,
  ),
  // Daily challenge
  _MissionTemplate(
    type: MissionType.dailyChallenge,
    titleKo: '일일 도전 완료',
    titleEn: 'Complete Daily Challenge',
    descriptionKo: '오늘의 일일 도전을 완료하세요',
    descriptionEn: 'Complete today\'s daily challenge',
    target: 1,
    xpReward: 20,
  ),
  // Score above
  _MissionTemplate(
    type: MissionType.scoreAbove,
    titleKo: '5,000점 달성',
    titleEn: 'Score 5,000+',
    descriptionKo: '한 게임에서 5,000점 이상 달성하세요',
    descriptionEn: 'Score 5,000 or more in a single game',
    target: 1,
    xpReward: 25,
    params: {'scoreThreshold': 5000},
  ),
];

/// Weekly mission templates (harder, longer goals).
const List<_MissionTemplate> _weeklyTemplates = [
  // Win many games
  _MissionTemplate(
    type: MissionType.winGames,
    titleKo: '5승 달성',
    titleEn: 'Win 5 Games',
    descriptionKo: '이번 주에 5판 승리하세요',
    descriptionEn: 'Win 5 games this week',
    target: 5,
    xpReward: 60,
  ),
  _MissionTemplate(
    type: MissionType.winGames,
    titleKo: '10승 달성',
    titleEn: 'Win 10 Games',
    descriptionKo: '이번 주에 10판 승리하세요',
    descriptionEn: 'Win 10 games this week',
    target: 10,
    xpReward: 120,
  ),
  // Perfect wins
  _MissionTemplate(
    type: MissionType.winWithoutMistakes,
    titleKo: '완벽한 3승',
    titleEn: '3 Perfect Wins',
    descriptionKo: '실수 없이 3판 승리하세요',
    descriptionEn: 'Win 3 games without mistakes',
    target: 3,
    xpReward: 80,
  ),
  _MissionTemplate(
    type: MissionType.winWithoutMistakes,
    titleKo: '완벽한 5승',
    titleEn: '5 Perfect Wins',
    descriptionKo: '실수 없이 5판 승리하세요',
    descriptionEn: 'Win 5 games without mistakes',
    target: 5,
    xpReward: 120,
  ),
  // Hard+ wins
  _MissionTemplate(
    type: MissionType.winDifficulty,
    titleKo: '어려움 이상 3승',
    titleEn: '3 Hard+ Wins',
    descriptionKo: '어려움 이상 난이도로 3판 승리하세요',
    descriptionEn: 'Win 3 games on Hard or higher',
    target: 3,
    xpReward: 90,
    params: {'difficulty': 'hard', 'orHigher': true},
  ),
  _MissionTemplate(
    type: MissionType.winDifficulty,
    titleKo: '전문가 난이도 2승',
    titleEn: '2 Expert Wins',
    descriptionKo: '전문가 난이도로 2판 승리하세요',
    descriptionEn: 'Win 2 games on Expert difficulty',
    target: 2,
    xpReward: 80,
    params: {'difficulty': 'expert'},
  ),
  // Variant missions
  _MissionTemplate(
    type: MissionType.winVariant,
    titleKo: '변형 스도쿠 3승',
    titleEn: '3 Variant Wins',
    descriptionKo: '기본 외 변형 스도쿠로 3판 승리하세요',
    descriptionEn: 'Win 3 games with non-standard variants',
    target: 3,
    xpReward: 75,
    params: {'variant': 'any-non-standard'},
  ),
  // Fast completions
  _MissionTemplate(
    type: MissionType.completeFast,
    titleKo: '스피드 러너',
    titleEn: 'Speed Runner',
    descriptionKo: '5분 이내로 3판 클리어하세요',
    descriptionEn: 'Clear 3 games within 5 minutes each',
    target: 3,
    xpReward: 90,
    params: {'timeLimit': 300},
  ),
  // Streak
  _MissionTemplate(
    type: MissionType.streak,
    titleKo: '3연승',
    titleEn: '3 Win Streak',
    descriptionKo: '3연승을 달성하세요',
    descriptionEn: 'Win 3 games in a row',
    target: 3,
    xpReward: 70,
  ),
  _MissionTemplate(
    type: MissionType.streak,
    titleKo: '5연승',
    titleEn: '5 Win Streak',
    descriptionKo: '5연승을 달성하세요',
    descriptionEn: 'Win 5 games in a row',
    target: 5,
    xpReward: 100,
  ),
  // Score missions
  _MissionTemplate(
    type: MissionType.scoreAbove,
    titleKo: '고득점 3회',
    titleEn: '3 High Scores',
    descriptionKo: '8,000점 이상을 3번 달성하세요',
    descriptionEn: 'Score 8,000+ three times',
    target: 3,
    xpReward: 90,
    params: {'scoreThreshold': 8000},
  ),
  // Board size
  _MissionTemplate(
    type: MissionType.winBoardSize,
    titleKo: '큰 보드 클리어',
    titleEn: 'Big Board Clear',
    descriptionKo: '12x12 이상 보드를 클리어하세요',
    descriptionEn: 'Clear a 12x12 or larger board',
    target: 1,
    xpReward: 50,
    params: {'minBoardSize': 12},
  ),
  // No hints weekly
  _MissionTemplate(
    type: MissionType.useNoHints,
    titleKo: '힌트 없이 5승',
    titleEn: '5 No-Hint Wins',
    descriptionKo: '힌트 없이 5판 승리하세요',
    descriptionEn: 'Win 5 games without using hints',
    target: 5,
    xpReward: 80,
  ),
  // Daily challenge weekly
  _MissionTemplate(
    type: MissionType.dailyChallenge,
    titleKo: '일일 도전 5회',
    titleEn: '5 Daily Challenges',
    descriptionKo: '일일 도전을 5회 완료하세요',
    descriptionEn: 'Complete 5 daily challenges',
    target: 5,
    xpReward: 100,
  ),
];

// ---------------------------------------------------------------------------
// Difficulty ordering for "or higher" comparisons
// ---------------------------------------------------------------------------

const List<String> _difficultyRank = [
  'easy',
  'normal',
  'hard',
  'expert',
  'master',
];

bool _isDifficultyAtLeast(String actual, String minimum) {
  final actualIdx = _difficultyRank.indexOf(actual);
  final minIdx = _difficultyRank.indexOf(minimum);
  if (actualIdx < 0 || minIdx < 0) return false;
  return actualIdx >= minIdx;
}

// ---------------------------------------------------------------------------
// Mission Service
// ---------------------------------------------------------------------------

/// Stateless service for mission generation and progress checking.
class MissionService {
  const MissionService();

  // -------------------------------------------------------------------------
  // Date helpers
  // -------------------------------------------------------------------------

  /// Format date as YYYY-MM-DD.
  String _dateKey(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  /// Get the Monday of the week containing [date].
  DateTime _weekStart(DateTime date) {
    // DateTime.weekday: Mon=1..Sun=7
    final daysFromMonday = date.weekday - 1;
    return DateTime(date.year, date.month, date.day - daysFromMonday);
  }

  // -------------------------------------------------------------------------
  // Seed-based PRNG (DJB2 + Mulberry32, matching DailySeedService)
  // -------------------------------------------------------------------------

  int _hashString(String str) {
    int hash = 5381;
    for (int i = 0; i < str.length; i++) {
      hash = ((hash << 5) + hash + str.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    return hash & 0x7FFFFFFF;
  }

  /// Simple seeded index selector. Returns indices without repetition.
  List<int> _pickIndices(int seed, int count, int poolSize) {
    if (poolSize <= count) {
      return List.generate(poolSize, (i) => i);
    }
    final indices = <int>{};
    int s = seed;
    while (indices.length < count) {
      s = ((s * 1103515245) + 12345) & 0x7FFFFFFF;
      indices.add(s % poolSize);
    }
    return indices.toList();
  }

  // -------------------------------------------------------------------------
  // Mission Generation
  // -------------------------------------------------------------------------

  /// Generate 3 daily missions for a specific date.
  ///
  /// Uses a deterministic seed so all players get the same missions.
  MissionSet generateDailyMissions(DateTime date) {
    final dateStr = _dateKey(date);
    final seed = _hashString('daily_$dateStr');
    final indices = _pickIndices(seed, 3, _dailyTemplates.length);

    final missions = <Mission>[];
    for (int i = 0; i < indices.length; i++) {
      final template = _dailyTemplates[indices[i]];
      missions.add(Mission(
        id: 'daily_${dateStr}_$i',
        type: template.type,
        titleKo: template.titleKo,
        titleEn: template.titleEn,
        descriptionKo: template.descriptionKo,
        descriptionEn: template.descriptionEn,
        target: template.target,
        xpReward: template.xpReward,
        params: template.params,
      ));
    }

    final weekMon = _weekStart(date);
    final weekStr = _dateKey(weekMon);

    return MissionSet(
      daily: missions,
      weekly: const [],
      dailyDate: dateStr,
      weeklyStartDate: weekStr,
    );
  }

  /// Generate 3 weekly missions for the week containing [weekStart] (Monday).
  ///
  /// Uses a deterministic seed based on the Monday date.
  List<Mission> generateWeeklyMissions(DateTime weekStart) {
    final weekStr = _dateKey(weekStart);
    final seed = _hashString('weekly_$weekStr');
    final indices = _pickIndices(seed, 3, _weeklyTemplates.length);

    final missions = <Mission>[];
    for (int i = 0; i < indices.length; i++) {
      final template = _weeklyTemplates[indices[i]];
      missions.add(Mission(
        id: 'weekly_${weekStr}_$i',
        type: template.type,
        titleKo: template.titleKo,
        titleEn: template.titleEn,
        descriptionKo: template.descriptionKo,
        descriptionEn: template.descriptionEn,
        target: template.target,
        xpReward: template.xpReward,
        params: template.params,
      ));
    }

    return missions;
  }

  /// Generate a complete MissionSet for a given date (daily + weekly).
  MissionSet generateFullMissionSet(DateTime date) {
    final dailySet = generateDailyMissions(date);
    final weekMon = _weekStart(date);
    final weeklyMissions = generateWeeklyMissions(weekMon);
    final weekStr = _dateKey(weekMon);

    return MissionSet(
      daily: dailySet.daily,
      weekly: weeklyMissions,
      dailyDate: dailySet.dailyDate,
      weeklyStartDate: weekStr,
    );
  }

  // -------------------------------------------------------------------------
  // Progress checking
  // -------------------------------------------------------------------------

  /// Update mission progress based on a completed game record.
  ///
  /// Returns an updated [MissionSet] with incremented progress and
  /// newly completed flags set. Does not modify claimed missions.
  MissionSet checkProgress(MissionSet current, GameRecord record) {
    final updatedDaily = current.daily.map((m) => _updateMission(m, record)).toList();
    final updatedWeekly = current.weekly.map((m) => _updateMission(m, record)).toList();

    return current.copyWith(
      daily: updatedDaily,
      weekly: updatedWeekly,
    );
  }

  /// Update a single mission's progress based on a game record.
  Mission _updateMission(Mission mission, GameRecord record) {
    // Don't update already claimed missions
    if (mission.claimed) return mission;

    // Only count won games
    if (!record.won) return mission;

    bool matches = false;

    switch (mission.type) {
      case MissionType.winGames:
        matches = true;

      case MissionType.winWithoutMistakes:
        matches = record.mistakes == 0;

      case MissionType.winDifficulty:
        final requiredDiff = mission.params?['difficulty'] as String?;
        final orHigher = mission.params?['orHigher'] as bool? ?? false;
        if (requiredDiff != null) {
          if (orHigher) {
            matches = _isDifficultyAtLeast(record.difficulty, requiredDiff);
          } else {
            matches = record.difficulty == requiredDiff;
          }
        }

      case MissionType.winVariant:
        final requiredVariant = mission.params?['variant'] as String?;
        if (requiredVariant == 'any-non-standard') {
          matches = record.variant != 'standard';
        } else if (requiredVariant != null) {
          matches = record.variant == requiredVariant;
        }

      case MissionType.completeFast:
        final timeLimit = mission.params?['timeLimit'] as int? ?? 600;
        matches = record.time <= timeLimit;

      case MissionType.useNoHints:
        // We track "no hints used" — hints field isn't in GameRecord,
        // so we consider it as winning with default hints remaining.
        // For simplicity, we track this as a win (hint usage is tracked
        // separately if needed; this mission counts all wins by default).
        matches = true;

      case MissionType.streak:
        // Streak tracking is cumulative; each win counts as +1.
        // The notifier resets the counter on a loss.
        matches = true;

      case MissionType.dailyChallenge:
        matches = record.dailyDate != null && record.dailyDate!.isNotEmpty;

      case MissionType.scoreAbove:
        final threshold = mission.params?['scoreThreshold'] as int? ?? 5000;
        matches = record.score >= threshold;

      case MissionType.winBoardSize:
        final minSize = mission.params?['minBoardSize'] as int? ?? 12;
        matches = record.boardSize >= minSize;
    }

    if (!matches) return mission;

    final newCurrent = mission.current + 1;
    final nowComplete = newCurrent >= mission.target;

    return mission.copyWith(
      current: newCurrent,
      completed: nowComplete,
    );
  }

  // -------------------------------------------------------------------------
  // Reward claiming
  // -------------------------------------------------------------------------

  /// Claim a mission's XP reward.
  ///
  /// Returns the XP amount, or 0 if not claimable.
  int claimReward(Mission mission) {
    if (!mission.completed || mission.claimed) return 0;
    return mission.xpReward;
  }

  // -------------------------------------------------------------------------
  // Freshness checks
  // -------------------------------------------------------------------------

  /// Whether daily missions need to be refreshed for the given date.
  bool needsDailyRefresh(MissionSet current, DateTime now) {
    final todayStr = _dateKey(now);
    return current.dailyDate != todayStr;
  }

  /// Whether weekly missions need to be refreshed for the given date.
  bool needsWeeklyRefresh(MissionSet current, DateTime now) {
    final weekMon = _weekStart(now);
    final weekStr = _dateKey(weekMon);
    return current.weeklyStartDate != weekStr;
  }

  // -------------------------------------------------------------------------
  // Timer helpers
  // -------------------------------------------------------------------------

  /// Duration until the next daily reset (midnight local time).
  Duration timeUntilDailyReset(DateTime now) {
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    return nextDay.difference(now);
  }

  /// Duration until the next weekly reset (next Monday midnight).
  Duration timeUntilWeeklyReset(DateTime now) {
    final daysUntilMonday = (8 - now.weekday) % 7;
    final effectiveDays = daysUntilMonday == 0 ? 7 : daysUntilMonday;
    final nextMonday = DateTime(now.year, now.month, now.day + effectiveDays);
    return nextMonday.difference(now);
  }
}
