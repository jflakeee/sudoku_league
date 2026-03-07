/// Awards Screen
///
/// ConsumerWidget displaying achievements grid (locked/unlocked) and
/// selectable profile titles. Two tabs: achievements and titles.
/// Connected to StorageProvider for achievements and TitleService for titles.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/achievement.dart';
import '../../core/models/title_model.dart';
import '../../core/providers/storage_provider.dart';
import '../../core/services/achievement_service.dart';
import '../../core/services/title_service.dart';

class AwardsScreen extends ConsumerStatefulWidget {
  const AwardsScreen({super.key});

  @override
  ConsumerState<AwardsScreen> createState() => _AwardsScreenState();
}

class _AwardsScreenState extends ConsumerState<AwardsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('어워드'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '업적'),
            Tab(text: '칭호'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _AchievementsTab(),
          _TitlesTab(),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Achievements tab
// ---------------------------------------------------------------------------

class _AchievementsTab extends ConsumerWidget {
  const _AchievementsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(storageServiceProvider);
    final unlockedMap = storage.loadAchievements();
    const service = AchievementService();
    final allAchievements = service.buildFullList(unlockedMap);
    final grouped = service.groupByCategory(allAchievements);

    final totalCount = AchievementDefinitions.all.length;
    final unlockedCount = allAchievements.where((a) => a.isUnlocked).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Progress header
        _AchievementProgressBar(
          unlocked: unlockedCount,
          total: totalCount,
        ),
        const SizedBox(height: 16),

        // Categories
        for (final cat in AchievementDefinitions.categories) ...[
          _CategoryHeader(category: cat),
          const SizedBox(height: 8),
          _AchievementGrid(achievements: grouped[cat.key] ?? []),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Achievement progress bar
// ---------------------------------------------------------------------------

class _AchievementProgressBar extends StatelessWidget {
  final int unlocked;
  final int total;

  const _AchievementProgressBar({required this.unlocked, required this.total});

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? unlocked / total : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('업적 달성률',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text('$unlocked / $total',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Category header
// ---------------------------------------------------------------------------

class _CategoryHeader extends StatelessWidget {
  final AchievementCategory category;

  const _CategoryHeader({required this.category});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        category.label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Achievement grid
// ---------------------------------------------------------------------------

class _AchievementGrid extends StatelessWidget {
  final List<Achievement> achievements;

  const _AchievementGrid({required this.achievements});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.85,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        final a = achievements[index];
        return _AchievementCard(achievement: a);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Single achievement card
// ---------------------------------------------------------------------------

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;

  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final isUnlocked = achievement.isUnlocked;

    return GestureDetector(
      onTap: () => _showAchievementDetail(context),
      child: Card(
        color: isUnlocked
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        elevation: isUnlocked ? 2 : 0,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isUnlocked ? achievement.icon : '?',
                style: TextStyle(
                  fontSize: 28,
                  color: isUnlocked ? null : Colors.grey,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                achievement.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isUnlocked ? null : Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              if (isUnlocked)
                const Text('달성',
                    style: TextStyle(fontSize: 10, color: Colors.green))
              else
                Text(
                  achievement.desc,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9, color: Colors.grey),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAchievementDetail(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Text(achievement.icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Expanded(child: Text(achievement.title)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(achievement.desc),
            if (achievement.isUnlocked) ...[
              const SizedBox(height: 12),
              Text(
                '달성일: ${_formatDate(achievement.unlockedAt!)}',
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(ctx).textTheme.bodySmall?.color),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final d = DateTime.parse(isoDate);
      return '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoDate;
    }
  }
}

// ---------------------------------------------------------------------------
// Titles tab
// ---------------------------------------------------------------------------

/// Provider for the active title id (allows reactive updates).
final _activeTitleProvider = StateProvider<String>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return storage.loadActiveTitle() ?? 'beginner';
});

class _TitlesTab extends ConsumerWidget {
  const _TitlesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(storageServiceProvider);
    final userXp = storage.loadUserXP();
    final level = userXp.level;
    final unlockedAchievements = storage.loadAchievements().keys.toSet();
    final activeTitleId = ref.watch(_activeTitleProvider);

    const titleService = TitleService();
    final availableTitles = titleService.getAvailableTitles(
      level: level,
      unlockedAchievements: unlockedAchievements,
    );
    final availableIds = availableTitles.map((t) => t.id).toSet();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Current title display
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('현재 칭호',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(
                  titleService.getTitleLabel(activeTitleId),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Text('Lv.$level',
                    style: TextStyle(
                        fontSize: 12,
                        color:
                            Theme.of(context).textTheme.bodySmall?.color)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Level-based titles
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            '레벨 칭호',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        ...TitleDefinitions.levelBased.map((t) => _TitleListTile(
              titleDef: t,
              isUnlocked: availableIds.contains(t.id),
              isActive: t.id == activeTitleId,
              onTap: availableIds.contains(t.id)
                  ? () => _setActiveTitle(ref, storage, t.id)
                  : null,
            )),

        const SizedBox(height: 16),

        // Achievement-based titles
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            '업적 칭호',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        ...TitleDefinitions.achievementBased.map((t) => _TitleListTile(
              titleDef: t,
              isUnlocked: availableIds.contains(t.id),
              isActive: t.id == activeTitleId,
              onTap: availableIds.contains(t.id)
                  ? () => _setActiveTitle(ref, storage, t.id)
                  : null,
            )),
        const SizedBox(height: 24),
      ],
    );
  }

  void _setActiveTitle(WidgetRef ref, StorageService storage, String titleId) {
    storage.saveActiveTitle(titleId);
    ref.read(_activeTitleProvider.notifier).state = titleId;
  }
}

// ---------------------------------------------------------------------------
// Title list tile
// ---------------------------------------------------------------------------

class _TitleListTile extends StatelessWidget {
  final TitleDef titleDef;
  final bool isUnlocked;
  final bool isActive;
  final VoidCallback? onTap;

  const _TitleListTile({
    required this.titleDef,
    required this.isUnlocked,
    required this.isActive,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isActive
          ? Theme.of(context).colorScheme.primaryContainer
          : isUnlocked
              ? null
              : Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ListTile(
        leading: isUnlocked
            ? Icon(Icons.military_tech,
                color: isActive
                    ? Theme.of(context).colorScheme.primary
                    : Colors.amber)
            : const Icon(Icons.lock_outline, color: Colors.grey),
        title: Text(
          titleDef.label,
          style: TextStyle(
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isUnlocked ? null : Colors.grey,
          ),
        ),
        subtitle: Text(
          _unlockCondition(),
          style: TextStyle(fontSize: 12, color: isUnlocked ? null : Colors.grey),
        ),
        trailing: isActive
            ? Chip(
                label: const Text('사용 중', style: TextStyle(fontSize: 11)),
                backgroundColor: Theme.of(context).colorScheme.primary,
                labelStyle: const TextStyle(color: Colors.white),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              )
            : isUnlocked
                ? const Text('탭하여 선택',
                    style: TextStyle(fontSize: 11, color: Colors.grey))
                : null,
        onTap: onTap,
      ),
    );
  }

  String _unlockCondition() {
    if (titleDef.isLevelBased) {
      return 'Lv.${titleDef.minLevel} 이상 - ${titleDef.description}';
    }
    return '업적 달성 필요 - ${titleDef.description}';
  }
}
