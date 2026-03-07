/// Season Model (P3-06)
///
/// Represents a competitive season with tiers, points, and rewards.

enum SeasonTier {
  bronze,
  silver,
  gold,
  platinum,
  diamond,
}

class SeasonReward {
  final String id;
  final String name;
  final String description;
  final SeasonTier requiredTier;
  final int requiredPoints;
  final bool claimed;

  const SeasonReward({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredTier,
    required this.requiredPoints,
    this.claimed = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'requiredTier': requiredTier.name,
        'requiredPoints': requiredPoints,
        'claimed': claimed,
      };

  factory SeasonReward.fromJson(Map<String, dynamic> json) {
    return SeasonReward(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      requiredTier: SeasonTier.values.firstWhere(
        (t) => t.name == json['requiredTier'],
        orElse: () => SeasonTier.bronze,
      ),
      requiredPoints: json['requiredPoints'] as int,
      claimed: json['claimed'] as bool? ?? false,
    );
  }
}

class Season {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final List<SeasonReward> rewards;

  const Season({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.rewards = const [],
  });

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  Duration get remainingTime {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return Duration.zero;
    return endDate.difference(now);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'rewards': rewards.map((r) => r.toJson()).toList(),
      };

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      id: json['id'] as String,
      name: json['name'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      rewards: (json['rewards'] as List<dynamic>?)
              ?.map((r) => SeasonReward.fromJson(r as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class SeasonProgress {
  final String seasonId;
  final int points;
  final SeasonTier tier;
  final List<String> claimedRewards;

  const SeasonProgress({
    required this.seasonId,
    this.points = 0,
    this.tier = SeasonTier.bronze,
    this.claimedRewards = const [],
  });

  SeasonProgress copyWith({
    int? points,
    SeasonTier? tier,
    List<String>? claimedRewards,
  }) {
    return SeasonProgress(
      seasonId: seasonId,
      points: points ?? this.points,
      tier: tier ?? this.tier,
      claimedRewards: claimedRewards ?? this.claimedRewards,
    );
  }

  Map<String, dynamic> toJson() => {
        'seasonId': seasonId,
        'points': points,
        'tier': tier.name,
        'claimedRewards': claimedRewards,
      };

  factory SeasonProgress.fromJson(Map<String, dynamic> json) {
    return SeasonProgress(
      seasonId: json['seasonId'] as String,
      points: json['points'] as int? ?? 0,
      tier: SeasonTier.values.firstWhere(
        (t) => t.name == json['tier'],
        orElse: () => SeasonTier.bronze,
      ),
      claimedRewards: (json['claimedRewards'] as List<dynamic>?)
              ?.cast<String>() ??
          const [],
    );
  }
}

/// Tier thresholds.
const seasonTierThresholds = {
  SeasonTier.bronze: 0,
  SeasonTier.silver: 500,
  SeasonTier.gold: 1500,
  SeasonTier.platinum: 3500,
  SeasonTier.diamond: 7000,
};

/// Get tier from points.
SeasonTier getTierFromPoints(int points) {
  if (points >= seasonTierThresholds[SeasonTier.diamond]!) return SeasonTier.diamond;
  if (points >= seasonTierThresholds[SeasonTier.platinum]!) return SeasonTier.platinum;
  if (points >= seasonTierThresholds[SeasonTier.gold]!) return SeasonTier.gold;
  if (points >= seasonTierThresholds[SeasonTier.silver]!) return SeasonTier.silver;
  return SeasonTier.bronze;
}
