/// History Screen
///
/// ConsumerStatefulWidget connected to StorageProvider.
/// Displays game history records with filtering, replay, and swipe-to-delete.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/game_constants.dart';
import '../../core/models/game_record.dart';
import '../../core/providers/storage_provider.dart';

// ---------------------------------------------------------------------------
// Filter options
// ---------------------------------------------------------------------------

const _filters = [
  ('all', '전체'),
  ('classic', '클래식'),
  ('timeAttack', '타임어택'),
  ('daily', '일일도전'),
];

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _currentFilter = 'all';
  List<GameRecord> _allHistory = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    final storage = ref.read(storageServiceProvider);
    setState(() {
      _allHistory = storage.loadHistory();
    });
  }

  List<GameRecord> get _filteredHistory {
    if (_currentFilter == 'all') return _allHistory;
    if (_currentFilter == 'daily') {
      return _allHistory.where((e) => e.dailyDate != null).toList();
    }
    return _allHistory
        .where((e) => e.mode == _currentFilter && e.dailyDate == null)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredHistory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('게임 기록'),
        actions: [
          if (_allHistory.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: '전체 삭제',
              onPressed: _confirmClearAll,
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          _FilterBar(
            currentFilter: _currentFilter,
            onFilterChanged: (f) => setState(() => _currentFilter = f),
          ),

          // List
          Expanded(
            child: filtered.isEmpty
                ? _EmptyState(filter: _currentFilter)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final record = filtered[index];
                      return _HistoryTile(
                        record: record,
                        onReplay: () => _handleReplay(record),
                        onDismissed: () => _handleDelete(record),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _handleReplay(GameRecord record) {
    if (record.puzzle == null || record.solution == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('리플레이 데이터가 없습니다.')),
      );
      return;
    }
    context.push('/game', extra: {
      'replay': true,
      'puzzle': record.puzzle,
      'solution': record.solution,
      'given': record.given,
      'difficulty': record.difficulty,
      'mode': record.mode,
      'boardSize': record.boardSize,
      'variant': record.variant,
      'dailyDate': record.dailyDate,
      'evenOddMap': record.evenOddMap,
      'cages': record.cagesData,
    });
  }

  void _handleDelete(GameRecord record) {
    setState(() {
      _allHistory.removeWhere((r) => r.id == record.id);
    });
    // Persist: re-save the list without this record
    _persistHistory();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('기록이 삭제되었습니다.'),
        action: SnackBarAction(
          label: '취소',
          onPressed: () {
            _loadHistory();
          },
        ),
      ),
    );
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('전체 삭제'),
        content: const Text('모든 게임 기록을 삭제하시겠습니까?\n이 작업은 되돌릴 수 없습니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              final storage = ref.read(storageServiceProvider);
              storage.clearHistory();
              setState(() => _allHistory = []);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }

  Future<void> _persistHistory() async {
    final storage = ref.read(storageServiceProvider);
    // Clear and re-add all (simplified approach)
    await storage.clearHistory();
    for (final record in _allHistory.reversed) {
      await storage.addHistoryRecord(record);
    }
  }
}

// ---------------------------------------------------------------------------
// Filter bar
// ---------------------------------------------------------------------------

class _FilterBar extends StatelessWidget {
  final String currentFilter;
  final ValueChanged<String> onFilterChanged;

  const _FilterBar({
    required this.currentFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: _filters.map((f) {
          final isActive = f.$1 == currentFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(f.$2),
              selected: isActive,
              onSelected: (_) => onFilterChanged(f.$1),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty state
// ---------------------------------------------------------------------------

class _EmptyState extends StatelessWidget {
  final String filter;

  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history, size: 64,
              color: Theme.of(context).disabledColor),
          const SizedBox(height: 12),
          const Text('게임 기록이 없습니다.',
              style: TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// History tile with swipe-to-delete
// ---------------------------------------------------------------------------

class _HistoryTile extends StatelessWidget {
  final GameRecord record;
  final VoidCallback onReplay;
  final VoidCallback onDismissed;

  const _HistoryTile({
    required this.record,
    required this.onReplay,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final diffLabel = kDifficultyLabels[record.difficulty] ?? record.difficulty;
    final modeLabel = record.dailyDate != null
        ? '일일도전'
        : record.mode == 'timeAttack'
            ? '타임어택'
            : '클래식';
    final variantLabel = kVariantLabels[record.variant];
    final sizeLabel = '${record.boardSize}x${record.boardSize}';
    final dateStr = _formatDate(record.completedAt);
    final timeStr = _formatTime(record.time);

    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: InkWell(
          onTap: onReplay,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Result icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: record.won
                        ? Colors.green.withAlpha(30)
                        : Colors.red.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    record.won ? Icons.emoji_events : Icons.close,
                    color: record.won ? Colors.green : Colors.red,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(diffLabel,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          _Badge(text: modeLabel),
                          if (variantLabel != null &&
                              record.variant != 'standard') ...[
                            const SizedBox(width: 4),
                            _Badge(text: variantLabel),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$dateStr  $sizeLabel  $timeStr  ${_formatNumber(record.score)}점',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                // Replay arrow
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String isoStr) {
    try {
      final d = DateTime.parse(isoStr);
      return '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoStr;
    }
  }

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
}

// ---------------------------------------------------------------------------
// Small badge widget
// ---------------------------------------------------------------------------

class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: TextStyle(
              fontSize: 10,
              color: Theme.of(context).colorScheme.onPrimaryContainer)),
    );
  }
}
