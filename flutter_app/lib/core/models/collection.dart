/// Collection Model (P3-09)
///
/// Collectible items earned through gameplay achievements.
/// Similar to a sticker book or achievement gallery.

enum CollectionCategory {
  badges,
  patterns,
  borders,
  backgrounds,
}

class CollectionItem {
  final String id;
  final String name;
  final String description;
  final CollectionCategory category;
  final String? iconAsset;
  final bool unlocked;
  final DateTime? unlockedAt;
  final String unlockCondition;

  const CollectionItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.iconAsset,
    this.unlocked = false,
    this.unlockedAt,
    required this.unlockCondition,
  });

  CollectionItem unlock() => CollectionItem(
        id: id,
        name: name,
        description: description,
        category: category,
        iconAsset: iconAsset,
        unlocked: true,
        unlockedAt: DateTime.now(),
        unlockCondition: unlockCondition,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category.name,
        'iconAsset': iconAsset,
        'unlocked': unlocked,
        'unlockedAt': unlockedAt?.toIso8601String(),
        'unlockCondition': unlockCondition,
      };

  factory CollectionItem.fromJson(Map<String, dynamic> json) {
    return CollectionItem(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: CollectionCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => CollectionCategory.badges,
      ),
      iconAsset: json['iconAsset'] as String?,
      unlocked: json['unlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
      unlockCondition: json['unlockCondition'] as String? ?? '',
    );
  }
}

class CollectionState {
  final List<CollectionItem> items;

  const CollectionState({this.items = const []});

  int get totalItems => items.length;
  int get unlockedItems => items.where((i) => i.unlocked).length;
  double get progress =>
      totalItems == 0 ? 0 : unlockedItems / totalItems;

  List<CollectionItem> byCategory(CollectionCategory category) =>
      items.where((i) => i.category == category).toList();

  CollectionState unlockItem(String id) {
    final updated = items.map((item) {
      if (item.id == id && !item.unlocked) return item.unlock();
      return item;
    }).toList();
    return CollectionState(items: updated);
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((i) => i.toJson()).toList(),
      };

  factory CollectionState.fromJson(Map<String, dynamic> json) {
    return CollectionState(
      items: (json['items'] as List<dynamic>?)
              ?.map((i) => CollectionItem.fromJson(i as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

/// Default collection items.
CollectionState defaultCollection() {
  return const CollectionState(items: [
    // Badges
    CollectionItem(id: 'badge_first_win', name: '첫 승리', description: '첫 게임 클리어', category: CollectionCategory.badges, unlockCondition: '게임 1회 클리어'),
    CollectionItem(id: 'badge_speed_demon', name: '스피드 데몬', description: '2분 이내 클리어', category: CollectionCategory.badges, unlockCondition: '2분 이내 클리어'),
    CollectionItem(id: 'badge_perfect', name: '퍼펙트', description: '실수 없이 클리어', category: CollectionCategory.badges, unlockCondition: '실수 0으로 클리어'),
    CollectionItem(id: 'badge_variant_master', name: '변형 마스터', description: '모든 변형 클리어', category: CollectionCategory.badges, unlockCondition: '7종 변형 각 1회 클리어'),
    CollectionItem(id: 'badge_size_master', name: '크기 마스터', description: '모든 크기 클리어', category: CollectionCategory.badges, unlockCondition: '5종 크기 각 1회 클리어'),
    CollectionItem(id: 'badge_streak_7', name: '7일 연속', description: '7일 연속 플레이', category: CollectionCategory.badges, unlockCondition: '7일 연속 출석'),
    CollectionItem(id: 'badge_streak_30', name: '30일 연속', description: '30일 연속 플레이', category: CollectionCategory.badges, unlockCondition: '30일 연속 출석'),
    CollectionItem(id: 'badge_100_wins', name: '100승', description: '총 100번 클리어', category: CollectionCategory.badges, unlockCondition: '100회 클리어'),

    // Patterns
    CollectionItem(id: 'pattern_dots', name: '도트 패턴', description: '셀 배경 도트 패턴', category: CollectionCategory.patterns, unlockCondition: '레벨 5 달성'),
    CollectionItem(id: 'pattern_stripes', name: '줄무늬 패턴', description: '셀 배경 줄무늬', category: CollectionCategory.patterns, unlockCondition: '레벨 10 달성'),
    CollectionItem(id: 'pattern_waves', name: '파도 패턴', description: '셀 배경 파도', category: CollectionCategory.patterns, unlockCondition: '레벨 15 달성'),

    // Borders
    CollectionItem(id: 'border_rounded', name: '둥근 테두리', description: '둥근 격자 테두리', category: CollectionCategory.borders, unlockCondition: '레벨 8 달성'),
    CollectionItem(id: 'border_double', name: '이중 테두리', description: '이중 격자 테두리', category: CollectionCategory.borders, unlockCondition: '전문가 난이도 클리어'),

    // Backgrounds
    CollectionItem(id: 'bg_gradient', name: '그라데이션', description: '그라데이션 배경', category: CollectionCategory.backgrounds, unlockCondition: '시즌 실버 달성'),
    CollectionItem(id: 'bg_starfield', name: '별빛', description: '별빛 배경', category: CollectionCategory.backgrounds, unlockCondition: '시즌 골드 달성'),
  ]);
}
