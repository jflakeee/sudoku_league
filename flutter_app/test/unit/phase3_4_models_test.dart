import 'package:flutter_test/flutter_test.dart';

import 'package:sudoku_league/core/models/tournament.dart';
import 'package:sudoku_league/core/models/strategy_guide.dart';
import 'package:sudoku_league/core/models/battle_pass.dart';
import 'package:sudoku_league/core/models/match_state.dart';
import 'package:sudoku_league/core/models/season.dart';
import 'package:sudoku_league/core/models/collection.dart';
import 'package:sudoku_league/core/models/premium_state.dart';

void main() {
  // ── Tournament ──────────────────────────────────────────────

  group('TournamentMatch', () {
    test('construction with defaults', () {
      const m = TournamentMatch(matchId: 'm1', round: 0, position: 0);
      expect(m.matchId, 'm1');
      expect(m.round, 0);
      expect(m.position, 0);
      expect(m.player1Id, isNull);
      expect(m.player2Id, isNull);
      expect(m.winnerId, isNull);
      expect(m.completed, false);
    });

    test('toJson / fromJson round-trip', () {
      const m = TournamentMatch(
        matchId: 'm1',
        round: 1,
        position: 2,
        player1Id: 'p1',
        player2Id: 'p2',
        winnerId: 'p1',
        player1Score: 100,
        player2Score: 80,
        completed: true,
      );
      final json = m.toJson();
      final restored = TournamentMatch.fromJson(json);
      expect(restored.matchId, m.matchId);
      expect(restored.round, m.round);
      expect(restored.position, m.position);
      expect(restored.player1Id, m.player1Id);
      expect(restored.player2Id, m.player2Id);
      expect(restored.winnerId, m.winnerId);
      expect(restored.player1Score, m.player1Score);
      expect(restored.player2Score, m.player2Score);
      expect(restored.completed, m.completed);
    });
  });

  group('Tournament', () {
    Tournament makeTournament({
      List<String> playerIds = const [],
      int maxPlayers = 8,
      List<TournamentMatch> matches = const [],
      int currentRound = 0,
    }) {
      return Tournament(
        id: 't1',
        name: 'Test Cup',
        startTime: DateTime.utc(2026, 1, 1),
        playerIds: playerIds,
        maxPlayers: maxPlayers,
        matches: matches,
        currentRound: currentRound,
      );
    }

    test('defaults', () {
      final t = makeTournament();
      expect(t.phase, TournamentPhase.registration);
      expect(t.format, TournamentFormat.singleElimination);
      expect(t.difficulty, 'normal');
      expect(t.variant, 'standard');
      expect(t.maxPlayers, 8);
      expect(t.entryFee, 0);
      expect(t.prizeXP, {1: 500, 2: 300, 3: 150});
    });

    test('isFull / playerCount', () {
      final notFull = makeTournament(
          playerIds: ['a', 'b'], maxPlayers: 4);
      expect(notFull.isFull, false);
      expect(notFull.playerCount, 2);

      final full = makeTournament(
          playerIds: ['a', 'b', 'c', 'd'], maxPlayers: 4);
      expect(full.isFull, true);
    });

    test('currentRoundMatches filters by round', () {
      final matches = [
        const TournamentMatch(
            matchId: 'm0', round: 0, position: 0, completed: true),
        const TournamentMatch(
            matchId: 'm1', round: 0, position: 1, completed: true),
        const TournamentMatch(matchId: 'm2', round: 1, position: 0),
      ];
      final t = makeTournament(matches: matches, currentRound: 1);
      expect(t.currentRoundMatches.length, 1);
      expect(t.currentRoundMatches.first.matchId, 'm2');
    });

    test('isCurrentRoundComplete', () {
      final incomplete = makeTournament(matches: [
        const TournamentMatch(
            matchId: 'm0', round: 0, position: 0, completed: false),
      ], currentRound: 0);
      expect(incomplete.isCurrentRoundComplete, false);

      final complete = makeTournament(matches: [
        const TournamentMatch(
            matchId: 'm0', round: 0, position: 0, completed: true),
        const TournamentMatch(
            matchId: 'm1', round: 0, position: 1, completed: true),
      ], currentRound: 0);
      expect(complete.isCurrentRoundComplete, true);
    });

    test('toJson / fromJson round-trip', () {
      final t = Tournament(
        id: 't1',
        name: 'Final',
        phase: TournamentPhase.inProgress,
        format: TournamentFormat.roundRobin,
        difficulty: 'hard',
        variant: 'diagonal',
        maxPlayers: 16,
        playerIds: const ['p1', 'p2'],
        matches: const [
          TournamentMatch(matchId: 'm0', round: 0, position: 0),
        ],
        currentRound: 0,
        totalRounds: 4,
        startTime: DateTime.utc(2026, 3, 1),
        endTime: DateTime.utc(2026, 3, 2),
        entryFee: 50,
        prizeXP: const {1: 1000, 2: 500},
      );
      final json = t.toJson();
      final restored = Tournament.fromJson(json);
      expect(restored.id, t.id);
      expect(restored.name, t.name);
      expect(restored.phase, TournamentPhase.inProgress);
      expect(restored.format, TournamentFormat.roundRobin);
      expect(restored.difficulty, 'hard');
      expect(restored.variant, 'diagonal');
      expect(restored.maxPlayers, 16);
      expect(restored.playerIds, ['p1', 'p2']);
      expect(restored.matches.length, 1);
      expect(restored.currentRound, 0);
      expect(restored.totalRounds, 4);
      expect(restored.startTime, DateTime.utc(2026, 3, 1));
      expect(restored.endTime, DateTime.utc(2026, 3, 2));
      expect(restored.entryFee, 50);
      expect(restored.prizeXP, {1: 1000, 2: 500});
    });

    test('generateBracket creates correct structure for 8 players', () {
      final players = List.generate(8, (i) => 'p$i');
      final bracket = Tournament.generateBracket(players, 3);
      // Round 0: 4 matches, Round 1: 2 matches, Round 2: 1 match = 7
      expect(bracket.length, 7);
      // Round 0 matches have players assigned
      final round0 = bracket.where((m) => m.round == 0).toList();
      expect(round0.length, 4);
      expect(round0[0].player1Id, 'p0');
      expect(round0[0].player2Id, 'p1');
      // Later rounds have no players yet
      final round2 = bracket.where((m) => m.round == 2).toList();
      expect(round2.length, 1);
      expect(round2[0].player1Id, isNull);
    });

    test('generateBracket with 4 players and 2 rounds', () {
      final bracket = Tournament.generateBracket(['a', 'b', 'c', 'd'], 2);
      // Round 0: 2 matches, Round 1: 1 match = 3
      expect(bracket.length, 3);
    });
  });

  // ── StrategyGuide ───────────────────────────────────────────

  group('StrategyStep', () {
    test('toJson / fromJson round-trip', () {
      const step = StrategyStep(
        descriptionKo: '설명',
        descriptionEn: 'description',
        highlightCells: [
          [0, 1],
          [2, 3],
        ],
      );
      final json = step.toJson();
      final restored = StrategyStep.fromJson(json);
      expect(restored.descriptionKo, '설명');
      expect(restored.descriptionEn, 'description');
      expect(restored.highlightCells, [
        [0, 1],
        [2, 3],
      ]);
      expect(restored.exampleBoard, isNull);
    });

    test('optional fields omitted in toJson when null', () {
      const step = StrategyStep(
        descriptionKo: 'a',
        descriptionEn: 'b',
      );
      final json = step.toJson();
      expect(json.containsKey('exampleBoard'), false);
      expect(json.containsKey('highlightCells'), false);
    });
  });

  group('StrategyGuide', () {
    test('toJson / fromJson round-trip', () {
      const guide = StrategyGuide(
        id: 'test',
        nameKo: '테스트',
        nameEn: 'Test',
        categoryKo: '기초',
        categoryEn: 'Basic',
        difficultyLevel: 2,
        summaryKo: '요약',
        summaryEn: 'summary',
        steps: [
          StrategyStep(descriptionKo: 's1', descriptionEn: 'step1'),
        ],
        relatedStrategies: ['other'],
      );
      final restored = StrategyGuide.fromJson(guide.toJson());
      expect(restored.id, 'test');
      expect(restored.nameKo, '테스트');
      expect(restored.difficultyLevel, 2);
      expect(restored.steps.length, 1);
      expect(restored.relatedStrategies, ['other']);
    });

    test('allStrategies is non-empty with expected IDs', () {
      expect(StrategyGuide.allStrategies.length, 12);
      final ids = StrategyGuide.allStrategies.map((s) => s.id).toList();
      expect(ids, contains('naked_single'));
      expect(ids, contains('x_wing'));
      expect(ids, contains('coloring'));
    });

    test('allStrategies difficulty levels span 1-4', () {
      final levels =
          StrategyGuide.allStrategies.map((s) => s.difficultyLevel).toSet();
      expect(levels, containsAll([1, 2, 3, 4]));
    });
  });

  // ── BattlePass ──────────────────────────────────────────────

  group('BattlePassReward', () {
    test('toJson / fromJson round-trip', () {
      const r = BattlePassReward(
        level: 5,
        name: 'Bonus XP',
        description: 'Get extra XP',
        isPremium: true,
        type: 'xp',
        value: 200,
      );
      final restored = BattlePassReward.fromJson(r.toJson());
      expect(restored.level, 5);
      expect(restored.name, 'Bonus XP');
      expect(restored.isPremium, true);
      expect(restored.type, 'xp');
      expect(restored.value, 200);
    });
  });

  group('BattlePass', () {
    test('defaults', () {
      const bp = BattlePass(seasonId: 's1');
      expect(bp.currentLevel, 1);
      expect(bp.currentXP, 0);
      expect(bp.xpPerLevel, 100);
      expect(bp.maxLevel, 50);
      expect(bp.hasPremium, false);
    });

    test('levelProgress computes correctly', () {
      const bp = BattlePass(seasonId: 's1', currentXP: 50, xpPerLevel: 100);
      expect(bp.levelProgress, 0.5);
    });

    test('addXP levels up once', () {
      const bp = BattlePass(seasonId: 's1', currentLevel: 1, currentXP: 80);
      final result = bp.addXP(50);
      // 80 + 50 = 130 => level up => level 2, xp 30
      expect(result.currentLevel, 2);
      expect(result.currentXP, 30);
    });

    test('addXP levels up multiple times', () {
      const bp = BattlePass(seasonId: 's1', currentLevel: 1, currentXP: 0);
      final result = bp.addXP(350);
      // 350 / 100 = 3 full levels + 50 remaining
      expect(result.currentLevel, 4);
      expect(result.currentXP, 50);
    });

    test('addXP caps at maxLevel', () {
      const bp = BattlePass(
          seasonId: 's1', currentLevel: 49, currentXP: 50, maxLevel: 50);
      final result = bp.addXP(200);
      expect(result.currentLevel, 50);
      // At max level, remaining XP stays
      expect(result.currentXP, 150);
    });

    test('toJson / fromJson round-trip', () {
      const bp = BattlePass(
        seasonId: 's1',
        currentLevel: 10,
        currentXP: 42,
        hasPremium: true,
        claimedFree: [1, 2, 3],
        claimedPremium: [1],
        rewards: [
          BattlePassReward(
            level: 1,
            name: 'R1',
            description: 'd',
            type: 'xp',
          ),
        ],
      );
      final restored = BattlePass.fromJson(bp.toJson());
      expect(restored.seasonId, 's1');
      expect(restored.currentLevel, 10);
      expect(restored.currentXP, 42);
      expect(restored.hasPremium, true);
      expect(restored.claimedFree, [1, 2, 3]);
      expect(restored.claimedPremium, [1]);
      expect(restored.rewards.length, 1);
    });
  });

  // ── MatchState / PlayerProgress / EloCalculator ─────────────

  group('PlayerProgress', () {
    test('defaults and progress', () {
      const p = PlayerProgress(uid: 'u1', displayName: 'A', totalCells: 50);
      expect(p.completedCells, 0);
      expect(p.mistakes, 0);
      expect(p.score, 0);
      expect(p.finished, false);
      expect(p.eloRating, 1000);
      expect(p.progress, 0.0);
    });

    test('progress calculation', () {
      const p = PlayerProgress(
          uid: 'u1', displayName: 'A', totalCells: 40, completedCells: 10);
      expect(p.progress, 0.25);
    });

    test('progress when totalCells is zero', () {
      const p =
          PlayerProgress(uid: 'u1', displayName: 'A', totalCells: 0);
      expect(p.progress, 0.0);
    });

    test('copyWith', () {
      const p = PlayerProgress(uid: 'u1', displayName: 'A', totalCells: 50);
      final updated =
          p.copyWith(completedCells: 10, mistakes: 1, finished: true);
      expect(updated.completedCells, 10);
      expect(updated.mistakes, 1);
      expect(updated.finished, true);
      expect(updated.uid, 'u1'); // unchanged
      expect(updated.totalCells, 50); // unchanged
    });

    test('toJson / fromJson round-trip', () {
      const p = PlayerProgress(
        uid: 'u1',
        displayName: 'Player',
        completedCells: 20,
        totalCells: 50,
        mistakes: 3,
        score: 500,
        finished: true,
        finishTime: 120,
        eloRating: 1200,
      );
      final restored = PlayerProgress.fromJson(p.toJson());
      expect(restored.uid, 'u1');
      expect(restored.completedCells, 20);
      expect(restored.totalCells, 50);
      expect(restored.mistakes, 3);
      expect(restored.score, 500);
      expect(restored.finished, true);
      expect(restored.finishTime, 120);
      expect(restored.eloRating, 1200);
    });
  });

  group('MatchState', () {
    MatchState makeMatch() {
      return MatchState(
        matchId: 'match1',
        difficulty: 'normal',
        puzzleSeed: 'seed123',
        player1: const PlayerProgress(
            uid: 'u1', displayName: 'A', totalCells: 50),
        player2: const PlayerProgress(
            uid: 'u2', displayName: 'B', totalCells: 50),
        createdAt: DateTime.utc(2026, 3, 1),
      );
    }

    test('defaults', () {
      final m = makeMatch();
      expect(m.phase, MatchPhase.waiting);
      expect(m.variant, 'standard');
      expect(m.boardSize, 9);
      expect(m.winnerId, isNull);
    });

    test('copyWith', () {
      final m = makeMatch();
      final updated = m.copyWith(
        phase: MatchPhase.playing,
        winnerId: 'u1',
        countdownSeconds: 3,
      );
      expect(updated.phase, MatchPhase.playing);
      expect(updated.winnerId, 'u1');
      expect(updated.countdownSeconds, 3);
      expect(updated.matchId, 'match1'); // unchanged
    });

    test('toJson / fromJson round-trip', () {
      final m = makeMatch().copyWith(phase: MatchPhase.finished);
      final restored = MatchState.fromJson(m.toJson());
      expect(restored.matchId, 'match1');
      expect(restored.phase, MatchPhase.finished);
      expect(restored.difficulty, 'normal');
      expect(restored.player1.uid, 'u1');
      expect(restored.player2.uid, 'u2');
      expect(restored.createdAt, DateTime.utc(2026, 3, 1));
    });
  });

  group('EloCalculator', () {
    test('equal ratings with player1 win', () {
      final (r1, r2) = EloCalculator.calculate(1000, 1000, 1.0);
      expect(r1, greaterThan(1000));
      expect(r2, lessThan(1000));
    });

    test('equal ratings with draw', () {
      final (r1, r2) = EloCalculator.calculate(1000, 1000, 0.5);
      // Draw between equal players: no change
      expect(r1, 1000);
      expect(r2, 1000);
    });

    test('equal ratings with player1 loss', () {
      final (r1, r2) = EloCalculator.calculate(1000, 1000, 0.0);
      expect(r1, lessThan(1000));
      expect(r2, greaterThan(1000));
    });

    test('ratings clamped to 100-3000 range', () {
      final (r1, _) = EloCalculator.calculate(100, 100, 0.0);
      expect(r1, greaterThanOrEqualTo(100));
    });
  });

  // ── Season ──────────────────────────────────────────────────

  group('SeasonReward', () {
    test('toJson / fromJson round-trip', () {
      const r = SeasonReward(
        id: 'r1',
        name: 'Badge',
        description: 'A badge',
        requiredTier: SeasonTier.gold,
        requiredPoints: 1500,
        claimed: true,
      );
      final restored = SeasonReward.fromJson(r.toJson());
      expect(restored.id, 'r1');
      expect(restored.requiredTier, SeasonTier.gold);
      expect(restored.requiredPoints, 1500);
      expect(restored.claimed, true);
    });
  });

  group('Season', () {
    test('isActive for future season', () {
      final future = Season(
        id: 's1',
        name: 'Future',
        startDate: DateTime.now().add(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 40)),
      );
      expect(future.isActive, false);
    });

    test('remainingTime returns zero for past season', () {
      final past = Season(
        id: 's1',
        name: 'Past',
        startDate: DateTime.utc(2020, 1, 1),
        endDate: DateTime.utc(2020, 2, 1),
      );
      expect(past.remainingTime, Duration.zero);
    });

    test('toJson / fromJson round-trip', () {
      final s = Season(
        id: 's1',
        name: 'Season 1',
        startDate: DateTime.utc(2026, 1, 1),
        endDate: DateTime.utc(2026, 4, 1),
        rewards: const [
          SeasonReward(
            id: 'r1',
            name: 'R',
            description: 'd',
            requiredTier: SeasonTier.silver,
            requiredPoints: 500,
          ),
        ],
      );
      final restored = Season.fromJson(s.toJson());
      expect(restored.id, 's1');
      expect(restored.name, 'Season 1');
      expect(restored.startDate, DateTime.utc(2026, 1, 1));
      expect(restored.rewards.length, 1);
    });
  });

  group('SeasonProgress', () {
    test('defaults', () {
      const sp = SeasonProgress(seasonId: 's1');
      expect(sp.points, 0);
      expect(sp.tier, SeasonTier.bronze);
      expect(sp.claimedRewards, isEmpty);
    });

    test('copyWith', () {
      const sp = SeasonProgress(seasonId: 's1');
      final updated = sp.copyWith(
        points: 2000,
        tier: SeasonTier.gold,
        claimedRewards: ['r1'],
      );
      expect(updated.points, 2000);
      expect(updated.tier, SeasonTier.gold);
      expect(updated.claimedRewards, ['r1']);
      expect(updated.seasonId, 's1');
    });

    test('toJson / fromJson round-trip', () {
      const sp = SeasonProgress(
        seasonId: 's1',
        points: 3500,
        tier: SeasonTier.platinum,
        claimedRewards: ['r1', 'r2'],
      );
      final restored = SeasonProgress.fromJson(sp.toJson());
      expect(restored.seasonId, 's1');
      expect(restored.points, 3500);
      expect(restored.tier, SeasonTier.platinum);
      expect(restored.claimedRewards, ['r1', 'r2']);
    });
  });

  group('getTierFromPoints', () {
    test('bronze at 0', () {
      expect(getTierFromPoints(0), SeasonTier.bronze);
    });
    test('silver at 500', () {
      expect(getTierFromPoints(500), SeasonTier.silver);
    });
    test('gold at 1500', () {
      expect(getTierFromPoints(1500), SeasonTier.gold);
    });
    test('platinum at 3500', () {
      expect(getTierFromPoints(3500), SeasonTier.platinum);
    });
    test('diamond at 7000', () {
      expect(getTierFromPoints(7000), SeasonTier.diamond);
    });
    test('diamond at 99999', () {
      expect(getTierFromPoints(99999), SeasonTier.diamond);
    });
  });

  // ── Collection ──────────────────────────────────────────────

  group('CollectionItem', () {
    test('construction defaults', () {
      const item = CollectionItem(
        id: 'i1',
        name: 'Item',
        description: 'desc',
        category: CollectionCategory.badges,
        unlockCondition: 'win once',
      );
      expect(item.unlocked, false);
      expect(item.unlockedAt, isNull);
      expect(item.iconAsset, isNull);
    });

    test('unlock sets unlocked to true and assigns unlockedAt', () {
      const item = CollectionItem(
        id: 'i1',
        name: 'Item',
        description: 'desc',
        category: CollectionCategory.patterns,
        unlockCondition: 'cond',
      );
      final unlocked = item.unlock();
      expect(unlocked.unlocked, true);
      expect(unlocked.unlockedAt, isNotNull);
      expect(unlocked.id, 'i1');
    });

    test('toJson / fromJson round-trip', () {
      final item = CollectionItem(
        id: 'i1',
        name: 'Item',
        description: 'desc',
        category: CollectionCategory.borders,
        iconAsset: 'icon.png',
        unlocked: true,
        unlockedAt: DateTime.utc(2026, 2, 1),
        unlockCondition: 'cond',
      );
      final restored = CollectionItem.fromJson(item.toJson());
      expect(restored.id, 'i1');
      expect(restored.category, CollectionCategory.borders);
      expect(restored.iconAsset, 'icon.png');
      expect(restored.unlocked, true);
      expect(restored.unlockedAt, DateTime.utc(2026, 2, 1));
    });
  });

  group('CollectionState', () {
    test('empty state', () {
      const cs = CollectionState();
      expect(cs.totalItems, 0);
      expect(cs.unlockedItems, 0);
      expect(cs.progress, 0.0);
    });

    test('progress and counts', () {
      final cs = CollectionState(items: [
        const CollectionItem(
            id: 'a', name: 'A', description: 'd',
            category: CollectionCategory.badges, unlockCondition: 'c',
            unlocked: true),
        const CollectionItem(
            id: 'b', name: 'B', description: 'd',
            category: CollectionCategory.badges, unlockCondition: 'c'),
        const CollectionItem(
            id: 'c', name: 'C', description: 'd',
            category: CollectionCategory.patterns, unlockCondition: 'c'),
      ]);
      expect(cs.totalItems, 3);
      expect(cs.unlockedItems, 1);
      expect(cs.progress, closeTo(1.0 / 3.0, 0.001));
    });

    test('byCategory filters correctly', () {
      final cs = CollectionState(items: [
        const CollectionItem(
            id: 'a', name: 'A', description: 'd',
            category: CollectionCategory.badges, unlockCondition: 'c'),
        const CollectionItem(
            id: 'b', name: 'B', description: 'd',
            category: CollectionCategory.patterns, unlockCondition: 'c'),
      ]);
      expect(cs.byCategory(CollectionCategory.badges).length, 1);
      expect(cs.byCategory(CollectionCategory.backgrounds).length, 0);
    });

    test('unlockItem unlocks the right item', () {
      final cs = CollectionState(items: [
        const CollectionItem(
            id: 'a', name: 'A', description: 'd',
            category: CollectionCategory.badges, unlockCondition: 'c'),
        const CollectionItem(
            id: 'b', name: 'B', description: 'd',
            category: CollectionCategory.badges, unlockCondition: 'c'),
      ]);
      final updated = cs.unlockItem('a');
      expect(updated.items[0].unlocked, true);
      expect(updated.items[1].unlocked, false);
    });

    test('toJson / fromJson round-trip', () {
      final cs = defaultCollection();
      final restored = CollectionState.fromJson(cs.toJson());
      expect(restored.items.length, cs.items.length);
      expect(restored.items.first.id, 'badge_first_win');
    });
  });

  group('defaultCollection', () {
    test('contains items in all categories', () {
      final dc = defaultCollection();
      for (final cat in CollectionCategory.values) {
        expect(dc.byCategory(cat), isNotEmpty,
            reason: '${cat.name} should have items');
      }
    });
  });

  // ── PremiumState ────────────────────────────────────────────

  group('PremiumState', () {
    test('free factory defaults', () {
      final ps = PremiumState.free();
      expect(ps.tier, SubscriptionTier.free);
      expect(ps.isActive, false);
      expect(ps.hintTokens, 0);
      expect(ps.purchasedThemes, isEmpty);
      expect(ps.purchasedItems, isEmpty);
    });

    test('feature gating for free users', () {
      final ps = PremiumState.free();
      expect(ps.showAds, true);
      expect(ps.hasUnlimitedHints, false);
      expect(ps.hasAllThemes, false);
      expect(ps.hasDetailedStats, false);
    });

    test('feature gating for premium users', () {
      const ps = PremiumState(
          tier: SubscriptionTier.monthly, isActive: true);
      expect(ps.showAds, false);
      expect(ps.hasUnlimitedHints, true);
      expect(ps.hasAllThemes, true);
      expect(ps.hasDetailedStats, true);
    });

    test('hasTheme checks purchased or active', () {
      const free = PremiumState(purchasedThemes: {'ocean'});
      expect(free.hasTheme('ocean'), true);
      expect(free.hasTheme('forest'), false);

      const premium = PremiumState(isActive: true);
      expect(premium.hasTheme('forest'), true);
    });

    test('copyWith', () {
      final ps = PremiumState.free();
      final updated = ps.copyWith(
        tier: SubscriptionTier.annual,
        isActive: true,
        hintTokens: 10,
        purchasedThemes: {'sunset'},
      );
      expect(updated.tier, SubscriptionTier.annual);
      expect(updated.isActive, true);
      expect(updated.hintTokens, 10);
      expect(updated.purchasedThemes, {'sunset'});
    });

    test('toJson / fromJson round-trip', () {
      final ps = PremiumState(
        tier: SubscriptionTier.annual,
        expiresAt: DateTime.utc(2027, 1, 1),
        isActive: true,
        hintTokens: 5,
        purchasedThemes: const {'ocean', 'forest'},
        purchasedItems: const {'badge_gold'},
      );
      final restored = PremiumState.fromJson(ps.toJson());
      expect(restored.tier, SubscriptionTier.annual);
      expect(restored.expiresAt, DateTime.utc(2027, 1, 1));
      expect(restored.isActive, true);
      expect(restored.hintTokens, 5);
      expect(restored.purchasedThemes.contains('ocean'), true);
      expect(restored.purchasedThemes.contains('forest'), true);
      expect(restored.purchasedItems.contains('badge_gold'), true);
    });

    test('fromJson with missing fields uses defaults', () {
      final restored = PremiumState.fromJson(<String, dynamic>{});
      expect(restored.tier, SubscriptionTier.free);
      expect(restored.isActive, false);
      expect(restored.hintTokens, 0);
    });
  });
}
