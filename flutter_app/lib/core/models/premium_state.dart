/// Premium State model (P3-04~05)
///
/// Tracks the user's premium/subscription status and purchased items.

enum SubscriptionTier {
  free,
  monthly,
  annual,
}

class PremiumState {
  final SubscriptionTier tier;
  final DateTime? expiresAt;
  final bool isActive;
  final int hintTokens;
  final Set<String> purchasedThemes;
  final Set<String> purchasedItems;

  const PremiumState({
    this.tier = SubscriptionTier.free,
    this.expiresAt,
    this.isActive = false,
    this.hintTokens = 0,
    this.purchasedThemes = const {},
    this.purchasedItems = const {},
  });

  factory PremiumState.free() => const PremiumState();

  /// Whether ads should be shown.
  bool get showAds => !isActive;

  /// Whether unlimited hints are available.
  bool get hasUnlimitedHints => isActive;

  /// Whether all themes are unlocked.
  bool get hasAllThemes => isActive;

  /// Whether detailed stats are available.
  bool get hasDetailedStats => isActive;

  /// Whether a specific theme is owned.
  bool hasTheme(String themeId) => isActive || purchasedThemes.contains(themeId);

  PremiumState copyWith({
    SubscriptionTier? tier,
    DateTime? expiresAt,
    bool? isActive,
    int? hintTokens,
    Set<String>? purchasedThemes,
    Set<String>? purchasedItems,
  }) {
    return PremiumState(
      tier: tier ?? this.tier,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      hintTokens: hintTokens ?? this.hintTokens,
      purchasedThemes: purchasedThemes ?? this.purchasedThemes,
      purchasedItems: purchasedItems ?? this.purchasedItems,
    );
  }

  Map<String, dynamic> toJson() => {
        'tier': tier.name,
        'expiresAt': expiresAt?.toIso8601String(),
        'isActive': isActive,
        'hintTokens': hintTokens,
        'purchasedThemes': purchasedThemes.toList(),
        'purchasedItems': purchasedItems.toList(),
      };

  factory PremiumState.fromJson(Map<String, dynamic> json) {
    return PremiumState(
      tier: SubscriptionTier.values.firstWhere(
        (t) => t.name == json['tier'],
        orElse: () => SubscriptionTier.free,
      ),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? false,
      hintTokens: json['hintTokens'] as int? ?? 0,
      purchasedThemes: json['purchasedThemes'] != null
          ? Set<String>.from(json['purchasedThemes'] as List)
          : const {},
      purchasedItems: json['purchasedItems'] != null
          ? Set<String>.from(json['purchasedItems'] as List)
          : const {},
    );
  }
}
