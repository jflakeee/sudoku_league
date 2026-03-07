/// Battle Pass model (P4-06)
///
/// Season-based progression track with free and premium tiers.

class BattlePassReward {
  final int level;
  final String name;
  final String description;
  final bool isPremium;
  final String type; // 'xp', 'theme', 'title', 'hints', 'badge'
  final dynamic value;

  const BattlePassReward({
    required this.level,
    required this.name,
    required this.description,
    this.isPremium = false,
    required this.type,
    this.value,
  });

  Map<String, dynamic> toJson() => {
        'level': level,
        'name': name,
        'description': description,
        'isPremium': isPremium,
        'type': type,
        'value': value,
      };

  factory BattlePassReward.fromJson(Map<String, dynamic> json) {
    return BattlePassReward(
      level: json['level'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      isPremium: json['isPremium'] as bool? ?? false,
      type: json['type'] as String,
      value: json['value'],
    );
  }
}

class BattlePass {
  final String seasonId;
  final int currentLevel;
  final int currentXP;
  final int xpPerLevel;
  final int maxLevel;
  final bool hasPremium;
  final List<int> claimedFree;
  final List<int> claimedPremium;
  final List<BattlePassReward> rewards;

  const BattlePass({
    required this.seasonId,
    this.currentLevel = 1,
    this.currentXP = 0,
    this.xpPerLevel = 100,
    this.maxLevel = 50,
    this.hasPremium = false,
    this.claimedFree = const [],
    this.claimedPremium = const [],
    this.rewards = const [],
  });

  double get levelProgress => currentXP / xpPerLevel;

  BattlePass addXP(int xp) {
    int newXP = currentXP + xp;
    int newLevel = currentLevel;
    while (newXP >= xpPerLevel && newLevel < maxLevel) {
      newXP -= xpPerLevel;
      newLevel++;
    }
    return BattlePass(
      seasonId: seasonId,
      currentLevel: newLevel,
      currentXP: newXP,
      xpPerLevel: xpPerLevel,
      maxLevel: maxLevel,
      hasPremium: hasPremium,
      claimedFree: claimedFree,
      claimedPremium: claimedPremium,
      rewards: rewards,
    );
  }

  Map<String, dynamic> toJson() => {
        'seasonId': seasonId,
        'currentLevel': currentLevel,
        'currentXP': currentXP,
        'xpPerLevel': xpPerLevel,
        'maxLevel': maxLevel,
        'hasPremium': hasPremium,
        'claimedFree': claimedFree,
        'claimedPremium': claimedPremium,
        'rewards': rewards.map((r) => r.toJson()).toList(),
      };

  factory BattlePass.fromJson(Map<String, dynamic> json) {
    return BattlePass(
      seasonId: json['seasonId'] as String,
      currentLevel: json['currentLevel'] as int? ?? 1,
      currentXP: json['currentXP'] as int? ?? 0,
      xpPerLevel: json['xpPerLevel'] as int? ?? 100,
      maxLevel: json['maxLevel'] as int? ?? 50,
      hasPremium: json['hasPremium'] as bool? ?? false,
      claimedFree: (json['claimedFree'] as List<dynamic>?)?.cast<int>() ?? const [],
      claimedPremium: (json['claimedPremium'] as List<dynamic>?)?.cast<int>() ?? const [],
      rewards: (json['rewards'] as List<dynamic>?)
              ?.map((r) => BattlePassReward.fromJson(r as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
