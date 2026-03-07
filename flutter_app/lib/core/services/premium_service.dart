/// Premium Service (P3-04~05) — STUB
///
/// Manages subscription status, in-app purchases, and premium feature gating.
/// Uses `in_app_purchase` or `RevenueCat` SDK for actual purchases.
///
/// STATUS: Stub implementation. All purchase methods are no-ops.
/// Requires Phase 3 IAP integration to become functional.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/premium_state.dart';

/// Product IDs for in-app purchases.
class PremiumProducts {
  static const monthlySubscription = 'sudoku_premium_monthly';
  static const annualSubscription = 'sudoku_premium_annual';
  static const hintTokens10 = 'sudoku_hints_10';
  static const themePack1 = 'sudoku_theme_pack_1';
  static const themePack2 = 'sudoku_theme_pack_2';
}

/// Premium state notifier.
class PremiumNotifier extends StateNotifier<PremiumState> {
  PremiumNotifier() : super(PremiumState.free());

  /// Initialize and check subscription status.
  Future<void> initialize() async {
    // TODO: Check existing purchases via IAP SDK
    // For now, start as free
  }

  /// Purchase a monthly subscription.
  Future<bool> purchaseMonthly() async {
    // TODO: Implement with in_app_purchase
    return false;
  }

  /// Purchase an annual subscription.
  Future<bool> purchaseAnnual() async {
    // TODO: Implement with in_app_purchase
    return false;
  }

  /// Purchase hint tokens.
  Future<bool> purchaseHintTokens(int count) async {
    // TODO: Implement with in_app_purchase
    state = state.copyWith(hintTokens: state.hintTokens + count);
    return true;
  }

  /// Use a hint token.
  bool useHintToken() {
    if (state.hasUnlimitedHints) return true;
    if (state.hintTokens <= 0) return false;
    state = state.copyWith(hintTokens: state.hintTokens - 1);
    return true;
  }

  /// Purchase a theme pack.
  Future<bool> purchaseThemePack(String packId) async {
    // TODO: Implement with in_app_purchase
    final themes = Set<String>.from(state.purchasedThemes)..add(packId);
    state = state.copyWith(purchasedThemes: themes);
    return true;
  }

  /// Restore purchases.
  Future<void> restorePurchases() async {
    // TODO: Implement with in_app_purchase
  }

  /// Set premium active (for testing or after verified purchase).
  void setActive(SubscriptionTier tier, DateTime expiresAt) {
    state = state.copyWith(
      tier: tier,
      expiresAt: expiresAt,
      isActive: true,
    );
  }

  /// Check and update subscription expiry.
  void checkExpiry() {
    if (state.expiresAt != null && state.expiresAt!.isBefore(DateTime.now())) {
      state = state.copyWith(
        isActive: false,
        tier: SubscriptionTier.free,
      );
    }
  }
}

/// Provider for premium state.
final premiumProvider =
    StateNotifierProvider<PremiumNotifier, PremiumState>((ref) {
  return PremiumNotifier();
});
