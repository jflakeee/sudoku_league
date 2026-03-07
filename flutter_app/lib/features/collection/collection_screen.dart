/// Collection Screen (P3-09)
///
/// Gallery of collectible items organized by category tabs.

import 'package:flutter/material.dart';

import '../../core/models/collection.dart';
import '../../core/theme/app_colors.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final collection = defaultCollection();

    return DefaultTabController(
      length: CollectionCategory.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('컬렉션'),
          bottom: TabBar(
            isScrollable: true,
            tabs: CollectionCategory.values
                .map((c) => Tab(text: _categoryName(c)))
                .toList(),
          ),
        ),
        body: Column(
          children: [
            // Progress header
            Padding(
              padding: const EdgeInsets.all(16),
              child: _ProgressHeader(collection: collection, colors: colors),
            ),

            // Category tabs
            Expanded(
              child: TabBarView(
                children: CollectionCategory.values.map((category) {
                  final items = collection.byCategory(category);
                  return _CategoryGrid(items: items, colors: colors);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _categoryName(CollectionCategory category) {
    switch (category) {
      case CollectionCategory.badges:
        return '뱃지';
      case CollectionCategory.patterns:
        return '패턴';
      case CollectionCategory.borders:
        return '테두리';
      case CollectionCategory.backgrounds:
        return '배경';
    }
  }
}

class _ProgressHeader extends StatelessWidget {
  final CollectionState collection;
  final AppColors colors;

  const _ProgressHeader({required this.collection, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.gridLine, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${collection.unlockedItems} / ${collection.totalItems}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '수집 완료',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              children: [
                CircularProgressIndicator(
                  value: collection.progress,
                  strokeWidth: 6,
                  backgroundColor: colors.gridLine.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation(colors.primary),
                ),
                Center(
                  child: Text(
                    '${(collection.progress * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final List<CollectionItem> items;
  final AppColors colors;

  const _CategoryGrid({required this.items, required this.colors});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          '아이템이 없습니다',
          style: TextStyle(color: colors.textSecondary),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _CollectionItemCard(item: items[index], colors: colors);
      },
    );
  }
}

class _CollectionItemCard extends StatelessWidget {
  final CollectionItem item;
  final AppColors colors;

  const _CollectionItemCard({required this.item, required this.colors});

  @override
  Widget build(BuildContext context) {
    final unlocked = item.unlocked;

    return Container(
      decoration: BoxDecoration(
        color: unlocked
            ? colors.cardBackground
            : colors.cardBackground.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked ? colors.primary.withOpacity(0.3) : colors.gridLine,
          width: unlocked ? 1.5 : 0.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            unlocked ? _getCategoryIcon(item.category) : Icons.lock_outline,
            size: 32,
            color: unlocked ? colors.primary : colors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            item.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: unlocked ? colors.textPrimary : colors.textSecondary,
            ),
          ),
          if (!unlocked) ...[
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                item.unlockCondition,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9,
                  color: colors.textSecondary.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getCategoryIcon(CollectionCategory category) {
    switch (category) {
      case CollectionCategory.badges:
        return Icons.military_tech;
      case CollectionCategory.patterns:
        return Icons.pattern;
      case CollectionCategory.borders:
        return Icons.border_style;
      case CollectionCategory.backgrounds:
        return Icons.wallpaper;
    }
  }
}
