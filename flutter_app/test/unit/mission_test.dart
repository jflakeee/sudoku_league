import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku_league/core/models/mission.dart';
import 'package:sudoku_league/core/models/game_record.dart';
import 'package:sudoku_league/core/services/mission_service.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Mission model tests
  // ---------------------------------------------------------------------------
  group('Mission', () {
    Mission createMission({
      String id = 'test_1',
      MissionType type = MissionType.winGames,
      int target = 3,
      int current = 0,
      int xpReward = 30,
      bool completed = false,
      bool claimed = false,
      Map<String, dynamic>? params,
    }) {
      return Mission(
        id: id,
        type: type,
        titleKo: '테스트',
        titleEn: 'Test',
        descriptionKo: '설명',
        descriptionEn: 'Description',
        target: target,
        current: current,
        xpReward: xpReward,
        completed: completed,
        claimed: claimed,
        params: params,
      );
    }

    test('construction sets all fields correctly', () {
      final m = createMission(
        id: 'daily_2026-03-07_0',
        type: MissionType.winDifficulty,
        target: 2,
        current: 1,
        xpReward: 50,
        completed: false,
        claimed: false,
        params: {'difficulty': 'hard'},
      );
      expect(m.id, 'daily_2026-03-07_0');
      expect(m.type, MissionType.winDifficulty);
      expect(m.target, 2);
      expect(m.current, 1);
      expect(m.xpReward, 50);
      expect(m.completed, false);
      expect(m.claimed, false);
      expect(m.params, {'difficulty': 'hard'});
    });

    test('isComplete returns true when current >= target', () {
      expect(createMission(target: 3, current: 3).isComplete, true);
      expect(createMission(target: 3, current: 4).isComplete, true);
      expect(createMission(target: 3, current: 2).isComplete, false);
    });

    test('progress returns correct ratio clamped to 0.0..1.0', () {
      expect(createMission(target: 4, current: 0).progress, 0.0);
      expect(createMission(target: 4, current: 2).progress, 0.5);
      expect(createMission(target: 4, current: 4).progress, 1.0);
      expect(createMission(target: 4, current: 6).progress, 1.0);
      expect(createMission(target: 0, current: 0).progress, 0.0);
    });

    test('copyWith creates a copy with updated fields', () {
      final original = createMission(target: 3, current: 1);
      final updated = original.copyWith(current: 2, completed: true);
      expect(updated.current, 2);
      expect(updated.completed, true);
      expect(updated.target, 3); // unchanged
      expect(updated.id, original.id); // unchanged
    });

    test('copyWith clearParams removes params', () {
      final m = createMission(params: {'key': 'value'});
      final cleared = m.copyWith(clearParams: true);
      expect(cleared.params, isNull);
    });

    test('toJson produces correct map', () {
      final m = createMission(
        id: 'daily_1',
        type: MissionType.completeFast,
        target: 1,
        current: 0,
        xpReward: 20,
        params: {'timeLimit': 600},
      );
      final json = m.toJson();
      expect(json['id'], 'daily_1');
      expect(json['type'], 'completeFast');
      expect(json['target'], 1);
      expect(json['current'], 0);
      expect(json['xpReward'], 20);
      expect(json['completed'], false);
      expect(json['claimed'], false);
      expect(json['params'], {'timeLimit': 600});
    });

    test('toJson omits params when null', () {
      final m = createMission();
      final json = m.toJson();
      expect(json.containsKey('params'), false);
    });

    test('fromJson round-trips correctly', () {
      final original = createMission(
        id: 'rt_1',
        type: MissionType.scoreAbove,
        target: 2,
        current: 1,
        xpReward: 40,
        completed: true,
        claimed: false,
        params: {'scoreThreshold': 5000},
      );
      final restored = Mission.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.type, original.type);
      expect(restored.target, original.target);
      expect(restored.current, original.current);
      expect(restored.xpReward, original.xpReward);
      expect(restored.completed, original.completed);
      expect(restored.claimed, original.claimed);
      expect(restored.params, original.params);
    });

    test('fromJson handles missing fields with defaults', () {
      final m = Mission.fromJson({});
      expect(m.id, '');
      expect(m.type, MissionType.winGames);
      expect(m.target, 1);
      expect(m.current, 0);
      expect(m.xpReward, 0);
      expect(m.completed, false);
      expect(m.claimed, false);
      expect(m.params, isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // MissionSet model tests
  // ---------------------------------------------------------------------------
  group('MissionSet', () {
    Mission _mission({
      bool completed = false,
      bool claimed = false,
    }) {
      return Mission(
        id: 'x',
        type: MissionType.winGames,
        titleKo: '',
        titleEn: '',
        descriptionKo: '',
        descriptionEn: '',
        target: 1,
        xpReward: 10,
        completed: completed,
        claimed: claimed,
      );
    }

    test('dailyCompleted counts completed daily missions', () {
      final set = MissionSet(daily: [
        _mission(completed: true),
        _mission(completed: false),
        _mission(completed: true),
      ]);
      expect(set.dailyCompleted, 2);
    });

    test('weeklyCompleted counts completed weekly missions', () {
      final set = MissionSet(weekly: [
        _mission(completed: true),
        _mission(completed: true),
        _mission(completed: true),
      ]);
      expect(set.weeklyCompleted, 3);
    });

    test('allDailyComplete returns true only when all completed', () {
      expect(
        MissionSet(daily: [
          _mission(completed: true),
          _mission(completed: true),
        ]).allDailyComplete,
        true,
      );
      expect(
        MissionSet(daily: [
          _mission(completed: true),
          _mission(completed: false),
        ]).allDailyComplete,
        false,
      );
      expect(const MissionSet().allDailyComplete, false);
    });

    test('unclaimedCount counts completed but unclaimed missions', () {
      final set = MissionSet(daily: [
        _mission(completed: true, claimed: false),
        _mission(completed: true, claimed: true),
        _mission(completed: false, claimed: false),
      ]);
      expect(set.dailyUnclaimedCount, 1);
    });

    test('weeklyUnclaimedCount counts completed but unclaimed weeklies', () {
      final set = MissionSet(weekly: [
        _mission(completed: true, claimed: false),
        _mission(completed: true, claimed: false),
        _mission(completed: false, claimed: false),
      ]);
      expect(set.weeklyUnclaimedCount, 2);
    });

    test('toJson/fromJson round-trips correctly', () {
      final original = MissionSet(
        daily: [_mission(completed: true, claimed: true)],
        weekly: [_mission(completed: false)],
        dailyDate: '2026-03-07',
        weeklyStartDate: '2026-03-02',
      );
      final restored = MissionSet.fromJson(original.toJson());
      expect(restored.daily.length, 1);
      expect(restored.daily[0].completed, true);
      expect(restored.weekly.length, 1);
      expect(restored.weekly[0].completed, false);
      expect(restored.dailyDate, '2026-03-07');
      expect(restored.weeklyStartDate, '2026-03-02');
    });

    test('fromJson handles missing fields with defaults', () {
      final set = MissionSet.fromJson({});
      expect(set.daily, isEmpty);
      expect(set.weekly, isEmpty);
      expect(set.dailyDate, '');
      expect(set.weeklyStartDate, '');
    });
  });

  // ---------------------------------------------------------------------------
  // MissionService tests
  // ---------------------------------------------------------------------------
  group('MissionService', () {
    const service = MissionService();

    group('generateDailyMissions', () {
      test('generates exactly 3 daily missions', () {
        final set = service.generateDailyMissions(DateTime(2026, 3, 7));
        expect(set.daily.length, 3);
      });

      test('sets correct dailyDate', () {
        final set = service.generateDailyMissions(DateTime(2026, 3, 7));
        expect(set.dailyDate, '2026-03-07');
      });

      test('mission IDs contain the date', () {
        final set = service.generateDailyMissions(DateTime(2026, 3, 7));
        for (final m in set.daily) {
          expect(m.id, startsWith('daily_2026-03-07_'));
        }
      });

      test('is deterministic - same date produces same missions', () {
        final set1 = service.generateDailyMissions(DateTime(2026, 3, 7));
        final set2 = service.generateDailyMissions(DateTime(2026, 3, 7));
        expect(set1.daily.map((m) => m.id), set2.daily.map((m) => m.id));
        expect(
          set1.daily.map((m) => m.type),
          set2.daily.map((m) => m.type),
        );
      });

      test('different dates produce different missions', () {
        final set1 = service.generateDailyMissions(DateTime(2026, 3, 7));
        final set2 = service.generateDailyMissions(DateTime(2026, 3, 8));
        // IDs differ because the date is embedded
        expect(set1.daily[0].id, isNot(set2.daily[0].id));
      });

      test('missions start with zero progress', () {
        final set = service.generateDailyMissions(DateTime(2026, 3, 7));
        for (final m in set.daily) {
          expect(m.current, 0);
          expect(m.completed, false);
          expect(m.claimed, false);
        }
      });
    });

    group('generateWeeklyMissions', () {
      test('generates exactly 3 weekly missions', () {
        final missions =
            service.generateWeeklyMissions(DateTime(2026, 3, 2)); // Monday
        expect(missions.length, 3);
      });

      test('mission IDs contain the week start date', () {
        final missions = service.generateWeeklyMissions(DateTime(2026, 3, 2));
        for (final m in missions) {
          expect(m.id, startsWith('weekly_2026-03-02_'));
        }
      });

      test('is deterministic for the same Monday', () {
        final m1 = service.generateWeeklyMissions(DateTime(2026, 3, 2));
        final m2 = service.generateWeeklyMissions(DateTime(2026, 3, 2));
        expect(m1.map((m) => m.id), m2.map((m) => m.id));
      });
    });

    group('needsDailyRefresh', () {
      test('returns true when dailyDate does not match today', () {
        final set = const MissionSet(dailyDate: '2026-03-06');
        expect(service.needsDailyRefresh(set, DateTime(2026, 3, 7)), true);
      });

      test('returns false when dailyDate matches today', () {
        final set = const MissionSet(dailyDate: '2026-03-07');
        expect(service.needsDailyRefresh(set, DateTime(2026, 3, 7)), false);
      });
    });

    group('needsWeeklyRefresh', () {
      test('returns true when weeklyStartDate does not match current Monday',
          () {
        // 2026-03-07 is a Saturday, Monday of that week is 2026-03-02
        final set = const MissionSet(weeklyStartDate: '2026-02-23');
        expect(service.needsWeeklyRefresh(set, DateTime(2026, 3, 7)), true);
      });

      test('returns false when weeklyStartDate matches current Monday', () {
        final set = const MissionSet(weeklyStartDate: '2026-03-02');
        expect(service.needsWeeklyRefresh(set, DateTime(2026, 3, 7)), false);
      });
    });

    group('checkProgress', () {
      GameRecord _wonRecord({
        String difficulty = 'easy',
        String variant = 'standard',
        int boardSize = 9,
        int mistakes = 0,
        int time = 300,
        int score = 6000,
        String? dailyDate,
      }) {
        return GameRecord(
          id: 'rec_1',
          completedAt: '2026-03-07T12:00:00',
          difficulty: difficulty,
          variant: variant,
          boardSize: boardSize,
          mistakes: mistakes,
          time: time,
          score: score,
          won: true,
          dailyDate: dailyDate,
        );
      }

      MissionSet _setWith(Mission m) {
        return MissionSet(daily: [m], weekly: []);
      }

      Mission _mission(MissionType type, {
        int target = 1,
        Map<String, dynamic>? params,
      }) {
        return Mission(
          id: 'test',
          type: type,
          titleKo: '',
          titleEn: '',
          descriptionKo: '',
          descriptionEn: '',
          target: target,
          xpReward: 10,
          params: params,
        );
      }

      test('winGames increments on any won game', () {
        final result = service.checkProgress(
          _setWith(_mission(MissionType.winGames)),
          _wonRecord(),
        );
        expect(result.daily[0].current, 1);
        expect(result.daily[0].completed, true);
      });

      test('winWithoutMistakes only increments on zero mistakes', () {
        final m = _mission(MissionType.winWithoutMistakes);
        final noMistakes = service.checkProgress(_setWith(m), _wonRecord(mistakes: 0));
        expect(noMistakes.daily[0].current, 1);

        final withMistakes = service.checkProgress(_setWith(m), _wonRecord(mistakes: 2));
        expect(withMistakes.daily[0].current, 0);
      });

      test('winDifficulty matches exact difficulty', () {
        final m = _mission(MissionType.winDifficulty, params: {'difficulty': 'hard'});

        final match = service.checkProgress(_setWith(m), _wonRecord(difficulty: 'hard'));
        expect(match.daily[0].current, 1);

        final noMatch = service.checkProgress(_setWith(m), _wonRecord(difficulty: 'easy'));
        expect(noMatch.daily[0].current, 0);
      });

      test('winDifficulty with orHigher matches higher difficulties', () {
        final m = _mission(
          MissionType.winDifficulty,
          params: {'difficulty': 'hard', 'orHigher': true},
        );

        final expert = service.checkProgress(_setWith(m), _wonRecord(difficulty: 'expert'));
        expect(expert.daily[0].current, 1);

        final normal = service.checkProgress(_setWith(m), _wonRecord(difficulty: 'normal'));
        expect(normal.daily[0].current, 0);
      });

      test('winVariant matches specific variant', () {
        final m = _mission(MissionType.winVariant, params: {'variant': 'diagonal'});

        final match = service.checkProgress(_setWith(m), _wonRecord(variant: 'diagonal'));
        expect(match.daily[0].current, 1);

        final noMatch = service.checkProgress(_setWith(m), _wonRecord(variant: 'standard'));
        expect(noMatch.daily[0].current, 0);
      });

      test('winVariant any-non-standard matches non-standard variants', () {
        final m = _mission(MissionType.winVariant, params: {'variant': 'any-non-standard'});

        final match = service.checkProgress(_setWith(m), _wonRecord(variant: 'killer'));
        expect(match.daily[0].current, 1);

        final noMatch = service.checkProgress(_setWith(m), _wonRecord(variant: 'standard'));
        expect(noMatch.daily[0].current, 0);
      });

      test('completeFast matches when time <= timeLimit', () {
        final m = _mission(MissionType.completeFast, params: {'timeLimit': 600});

        final fast = service.checkProgress(_setWith(m), _wonRecord(time: 500));
        expect(fast.daily[0].current, 1);

        final slow = service.checkProgress(_setWith(m), _wonRecord(time: 700));
        expect(slow.daily[0].current, 0);
      });

      test('scoreAbove matches when score >= threshold', () {
        final m = _mission(MissionType.scoreAbove, params: {'scoreThreshold': 5000});

        final high = service.checkProgress(_setWith(m), _wonRecord(score: 6000));
        expect(high.daily[0].current, 1);

        final low = service.checkProgress(_setWith(m), _wonRecord(score: 4000));
        expect(low.daily[0].current, 0);
      });

      test('winBoardSize matches when boardSize >= minBoardSize', () {
        final m = _mission(MissionType.winBoardSize, params: {'minBoardSize': 12});

        final big = service.checkProgress(_setWith(m), _wonRecord(boardSize: 16));
        expect(big.daily[0].current, 1);

        final small = service.checkProgress(_setWith(m), _wonRecord(boardSize: 9));
        expect(small.daily[0].current, 0);
      });

      test('dailyChallenge matches when dailyDate is present', () {
        final m = _mission(MissionType.dailyChallenge);

        final daily = service.checkProgress(_setWith(m), _wonRecord(dailyDate: '2026-03-07'));
        expect(daily.daily[0].current, 1);

        final regular = service.checkProgress(_setWith(m), _wonRecord());
        expect(regular.daily[0].current, 0);
      });

      test('does not update claimed missions', () {
        final m = _mission(MissionType.winGames).copyWith(
          current: 1,
          completed: true,
          claimed: true,
        );
        final result = service.checkProgress(_setWith(m), _wonRecord());
        expect(result.daily[0].current, 1); // unchanged
      });

      test('does not count lost games', () {
        final m = _mission(MissionType.winGames);
        final lostRecord = GameRecord(
          id: 'rec',
          completedAt: '2026-03-07',
          difficulty: 'easy',
          won: false,
        );
        final result = service.checkProgress(_setWith(m), lostRecord);
        expect(result.daily[0].current, 0);
      });
    });

    group('claimReward', () {
      test('returns xpReward for completed unclaimed mission', () {
        final m = Mission(
          id: 'x',
          type: MissionType.winGames,
          titleKo: '',
          titleEn: '',
          descriptionKo: '',
          descriptionEn: '',
          target: 1,
          current: 1,
          xpReward: 30,
          completed: true,
          claimed: false,
        );
        expect(service.claimReward(m), 30);
      });

      test('returns 0 for already claimed mission', () {
        final m = Mission(
          id: 'x',
          type: MissionType.winGames,
          titleKo: '',
          titleEn: '',
          descriptionKo: '',
          descriptionEn: '',
          target: 1,
          current: 1,
          xpReward: 30,
          completed: true,
          claimed: true,
        );
        expect(service.claimReward(m), 0);
      });

      test('returns 0 for incomplete mission', () {
        final m = Mission(
          id: 'x',
          type: MissionType.winGames,
          titleKo: '',
          titleEn: '',
          descriptionKo: '',
          descriptionEn: '',
          target: 3,
          current: 1,
          xpReward: 30,
          completed: false,
          claimed: false,
        );
        expect(service.claimReward(m), 0);
      });
    });

    group('timeUntilDailyReset', () {
      test('returns duration until midnight', () {
        final now = DateTime(2026, 3, 7, 18, 30); // 6:30 PM
        final d = service.timeUntilDailyReset(now);
        expect(d.inHours, 5);
        expect(d.inMinutes, 5 * 60 + 30);
      });

      test('returns ~24h at start of day', () {
        final now = DateTime(2026, 3, 7, 0, 0, 1); // 00:00:01
        final d = service.timeUntilDailyReset(now);
        // Should be 23:59:59
        expect(d.inHours, 23);
      });
    });

    group('timeUntilWeeklyReset', () {
      test('returns duration until next Monday from Saturday', () {
        // 2026-03-07 is Saturday (weekday=6)
        final now = DateTime(2026, 3, 7, 12, 0);
        final d = service.timeUntilWeeklyReset(now);
        // Next Monday is 2026-03-09, 12 hours from Saturday noon = 1.5 days
        expect(d.inHours, 36);
      });

      test('returns 7 days from Monday midnight', () {
        // 2026-03-02 is Monday (weekday=1)
        final now = DateTime(2026, 3, 2, 0, 0);
        final d = service.timeUntilWeeklyReset(now);
        expect(d.inDays, 7);
      });
    });
  });
}
