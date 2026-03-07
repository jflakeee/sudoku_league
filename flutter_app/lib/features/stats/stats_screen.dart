/// Stats Screen
///
/// ConsumerWidget connected to StatsNotifier.
/// Displays per-difficulty game statistics with 5 difficulty tabs,
/// including games played, win rate, time records, streaks, and high scores.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/game_constants.dart';
import '../../core/models/stats.dart';
import '../../core/providers/stats_notifier.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _activeMode = 'classic';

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
        title: const Text('통계'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _tabs.map((t) => Tab(text: t.$2)).toList(),
        ),
        actions: [
          // Mode toggle
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: '모드 선택',
            onSelected: (mode) => setState(() => _activeMode = mode),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: 'classic',
                checked: _activeMode == 'classic',
                child: const Text('클래식'),
              ),
              CheckedPopupMenuItem(
                value: 'timeAttack',
                checked: _activeMode == 'timeAttack',
                child: const Text('타임어택'),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) {
          final stats = statsState.forMode(_activeMode);
          final ds = stats[tab.$1];
          return _StatsTabContent(difficulty: tab.$1, ds: ds);
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stats tab content for a single difficulty
// ---------------------------------------------------------------------------

class _StatsTabContent extends StatelessWidget {
  final String difficulty;
  final DifficultyStats ds;

  const _StatsTabContent({required this.difficulty, required this.ds});

  @override
  Widget build(BuildContext context) {
    final winRate =
        ds.gamesStarted > 0 ? (ds.gamesWon / ds.gamesStarted * 100) : 0.0;
    final avgTime =
        ds.gamesWon > 0 ? (ds.totalTime / ds.gamesWon).round() : 0;
    final noMistakeRate =
        ds.gamesWon > 0 ? (ds.noMistakeWins / ds.gamesWon * 100) : 0.0;
    final hs = ds.highScores;

    final diffLabel = kDifficultyLabels[difficulty] ?? difficulty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Header card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(diffLabel,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        )),
                const SizedBox(height: 4),
                Text('${ds.gamesWon}승 / ${ds.gamesStarted}게임',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Games section
        _StatsSectionCard(
          title: '게임',
          icon: Icons.sports_esports,
          children: [
            _StatRowWithBar(
              label: '시작한 게임',
              value: _formatNumber(ds.gamesStarted),
            ),
            _StatRowWithBar(
              label: '승리한 게임',
              value: _formatNumber(ds.gamesWon),
            ),
            _StatRowWithBar(
              label: '승률',
              value: '${winRate.round()}%',
              barPercent: winRate,
              barColor: _winRateColor(winRate),
            ),
            _StatRowWithBar(
              label: '실수 없이 승리',
              value: _formatNumber(ds.noMistakeWins),
              barPercent: noMistakeRate,
              barColor: Colors.amber,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Time section
        _StatsSectionCard(
          title: '시간',
          icon: Icons.timer,
          children: [
            _StatRowWithBar(
              label: '최고 시간',
              value: _formatTime(ds.bestTime),
            ),
            _StatRowWithBar(
              label: '평균 시간',
              value: _formatTime(avgTime),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Streaks section
        _StatsSectionCard(
          title: '연승',
          icon: Icons.local_fire_department,
          children: [
            _StatRowWithBar(
              label: '현재 연승',
              value: _formatNumber(ds.currentStreak),
            ),
            _StatRowWithBar(
              label: '최고 연승',
              value: _formatNumber(ds.bestStreak),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // High scores section
        _StatsSectionCard(
          title: '최고 점수',
          icon: Icons.emoji_events,
          children: [
            _HighScoreRow(label: '오늘', value: hs.today, maxValue: _hsMax(hs)),
            _HighScoreRow(
                label: '이번 주', value: hs.thisWeek, maxValue: _hsMax(hs)),
            _HighScoreRow(
                label: '이번 달', value: hs.thisMonth, maxValue: _hsMax(hs)),
            _HighScoreRow(
                label: '전체', value: hs.allTime, maxValue: _hsMax(hs)),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  int _hsMax(HighScores hs) {
    final vals = [hs.today, hs.thisWeek, hs.thisMonth, hs.allTime];
    int m = 1;
    for (final v in vals) {
      if (v > m) m = v;
    }
    return m;
  }

  Color _winRateColor(double rate) {
    if (rate >= 80) return Colors.green;
    if (rate >= 50) return Colors.orange;
    return Colors.red;
  }

  static String _formatTime(int seconds) {
    if (seconds <= 0) return '--:--';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static String _formatNumber(int n) {
    if (n == 0) return '0';
    // Simple thousands separator
    final str = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buf.write(',');
      buf.write(str[i]);
    }
    return buf.toString();
  }
}

// ---------------------------------------------------------------------------
// Section card
// ---------------------------------------------------------------------------

class _StatsSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _StatsSectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stat row with optional progress bar
// ---------------------------------------------------------------------------

class _StatRowWithBar extends StatelessWidget {
  final String label;
  final String value;
  final double? barPercent;
  final Color? barColor;

  const _StatRowWithBar({
    required this.label,
    required this.value,
    this.barPercent,
    this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 14)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          if (barPercent != null) ...[
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (barPercent! / 100).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(
                    barColor ?? Theme.of(context).colorScheme.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// High score row
// ---------------------------------------------------------------------------

class _HighScoreRow extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;

  const _HighScoreRow({
    required this.label,
    required this.value,
    required this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    final percent = maxValue > 0 ? (value / maxValue * 100) : 0.0;
    return _StatRowWithBar(
      label: label,
      value: _StatsTabContent._formatNumber(value),
      barPercent: percent,
      barColor: Theme.of(context).colorScheme.tertiary,
    );
  }
}
