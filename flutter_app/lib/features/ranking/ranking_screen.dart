/// Ranking Screen
///
/// ConsumerWidget displaying local high score rankings per difficulty.
/// Shows high scores from stats data with difficulty tabs.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/game_constants.dart';
import '../../core/models/stats.dart';
import '../../core/providers/stats_notifier.dart';

class RankingScreen extends ConsumerStatefulWidget {
  const RankingScreen({super.key});

  @override
  ConsumerState<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends ConsumerState<RankingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _tabs = [
    ('easy', '쉬움'),
    ('normal', '보통'),
    ('hard', '어려움'),
    ('expert', '전문가'),
    ('master', '마스터'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsState = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('랭킹'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _tabs.map((t) => Tab(text: t.$2)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) {
          return _RankingTab(
            difficulty: tab.$1,
            classicStats: statsState.classic[tab.$1],
            timeAttackStats: statsState.timeAttack[tab.$1],
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ranking tab content
// ---------------------------------------------------------------------------

class _RankingTab extends StatelessWidget {
  final String difficulty;
  final DifficultyStats classicStats;
  final DifficultyStats timeAttackStats;

  const _RankingTab({
    required this.difficulty,
    required this.classicStats,
    required this.timeAttackStats,
  });

  @override
  Widget build(BuildContext context) {
    final diffLabel = kDifficultyLabels[difficulty] ?? difficulty;
    final classicHs = classicStats.highScores;
    final taHs = timeAttackStats.highScores;

    // Build combined ranking entries from high scores
    final entries = <_RankEntry>[
      if (classicHs.allTime > 0)
        _RankEntry(
            mode: '클래식',
            period: '전체',
            score: classicHs.allTime,
            bestTime: classicStats.bestTime),
      if (classicHs.thisMonth > 0)
        _RankEntry(
            mode: '클래식',
            period: '이번 달',
            score: classicHs.thisMonth,
            bestTime: classicStats.bestTime),
      if (classicHs.thisWeek > 0)
        _RankEntry(
            mode: '클래식',
            period: '이번 주',
            score: classicHs.thisWeek,
            bestTime: classicStats.bestTime),
      if (classicHs.today > 0)
        _RankEntry(
            mode: '클래식',
            period: '오늘',
            score: classicHs.today,
            bestTime: classicStats.bestTime),
      if (taHs.allTime > 0)
        _RankEntry(
            mode: '타임어택',
            period: '전체',
            score: taHs.allTime,
            bestTime: timeAttackStats.bestTime),
      if (taHs.thisMonth > 0)
        _RankEntry(
            mode: '타임어택',
            period: '이번 달',
            score: taHs.thisMonth,
            bestTime: timeAttackStats.bestTime),
      if (taHs.thisWeek > 0)
        _RankEntry(
            mode: '타임어택',
            period: '이번 주',
            score: taHs.thisWeek,
            bestTime: timeAttackStats.bestTime),
      if (taHs.today > 0)
        _RankEntry(
            mode: '타임어택',
            period: '오늘',
            score: taHs.today,
            bestTime: timeAttackStats.bestTime),
    ];

    // Sort by score descending
    entries.sort((a, b) => b.score.compareTo(a.score));

    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 64,
                color: Theme.of(context).disabledColor),
            const SizedBox(height: 12),
            Text('$diffLabel 랭킹 데이터가 없습니다.',
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 8),
            const Text('게임을 클리어하면 여기에 표시됩니다.',
                style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          // Header: top score card
          final top = entries.first;
          return _TopScoreCard(entry: top, diffLabel: diffLabel);
        }

        final entry = entries[index - 1];
        final rank = index;

        return _RankTile(rank: rank, entry: entry);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Rank entry data
// ---------------------------------------------------------------------------

class _RankEntry {
  final String mode;
  final String period;
  final int score;
  final int bestTime;

  const _RankEntry({
    required this.mode,
    required this.period,
    required this.score,
    required this.bestTime,
  });
}

// ---------------------------------------------------------------------------
// Top score card
// ---------------------------------------------------------------------------

class _TopScoreCard extends StatelessWidget {
  final _RankEntry entry;
  final String diffLabel;

  const _TopScoreCard({required this.entry, required this.diffLabel});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.emoji_events, size: 48,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text('$diffLabel 최고 점수',
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(
              _formatNumber(entry.score),
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${entry.mode} - ${entry.period}  |  최고 시간: ${_formatTime(entry.bestTime)}',
              style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).textTheme.bodySmall?.color),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rank tile
// ---------------------------------------------------------------------------

class _RankTile extends StatelessWidget {
  final int rank;
  final _RankEntry entry;

  const _RankTile({required this.rank, required this.entry});

  @override
  Widget build(BuildContext context) {
    final medalColor = rank <= 3
        ? [Colors.amber, Colors.grey[400]!, Colors.brown[300]!][rank - 1]
        : null;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: medalColor?.withAlpha(40) ??
                Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: rank <= 3
                ? Icon(Icons.emoji_events, size: 18, color: medalColor)
                : Text('$rank',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
          ),
        ),
        title: Text(_formatNumber(entry.score),
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold)),
        subtitle: Text('${entry.mode} - ${entry.period}',
            style: const TextStyle(fontSize: 12)),
        trailing: Text(
          _formatTime(entry.bestTime),
          style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).textTheme.bodySmall?.color),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String _formatTime(int seconds) {
  if (seconds <= 0) return '--:--';
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String _formatNumber(int n) {
  if (n == 0) return '0';
  final str = n.toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) buf.write(',');
    buf.write(str[i]);
  }
  return buf.toString();
}
