/// Mission Notifier — State management for the daily/weekly mission system.
///
/// Manages mission lifecycle: generation, progress tracking, reward claiming,
/// and daily/weekly refresh. Persists to Hive via StorageService.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_record.dart';
import '../models/mission.dart';
import '../services/mission_service.dart';
import 'storage_provider.dart';

// ---------------------------------------------------------------------------
// Mission Notifier
// ---------------------------------------------------------------------------

/// StateNotifier that manages the daily/weekly mission system.
///
/// On initialization, loads persisted missions from storage and checks
/// whether daily or weekly missions need to be refreshed. Call
/// [onGameComplete] after each game to update progress.
class MissionNotifier extends StateNotifier<MissionSet> {
  final Ref _ref;
  final MissionService _service;

  MissionNotifier(this._ref, {MissionService service = const MissionService()})
      : _service = service,
        super(const MissionSet()) {
    _init();
  }

  // -------------------------------------------------------------------------
  // Initialization
  // -------------------------------------------------------------------------

  void _init() {
    final storage = _ref.read(storageServiceProvider);
    final json = storage.loadMissionsJson();

    if (json != null) {
      try {
        state = MissionSet.fromJson(json);
      } catch (_) {
        // Corrupted data — will regenerate below.
      }
    }

    // Check freshness and generate if needed
    refreshIfNeeded();
  }

  // -------------------------------------------------------------------------
  // Refresh
  // -------------------------------------------------------------------------

  /// Check and refresh daily/weekly missions if the date has changed.
  void refreshIfNeeded() {
    final now = DateTime.now();
    bool changed = false;

    if (_service.needsDailyRefresh(state, now)) {
      final dailySet = _service.generateDailyMissions(now);
      state = state.copyWith(
        daily: dailySet.daily,
        dailyDate: dailySet.dailyDate,
      );
      changed = true;
    }

    if (_service.needsWeeklyRefresh(state, now)) {
      final weekMon = DateTime(now.year, now.month, now.day - (now.weekday - 1));
      final weeklyMissions = _service.generateWeeklyMissions(weekMon);
      final weekStr = '${weekMon.year}-${weekMon.month.toString().padLeft(2, '0')}-'
          '${weekMon.day.toString().padLeft(2, '0')}';
      state = state.copyWith(
        weekly: weeklyMissions,
        weeklyStartDate: weekStr,
      );
      changed = true;
    }

    if (changed) {
      _persist();
    }
  }

  // -------------------------------------------------------------------------
  // Progress tracking
  // -------------------------------------------------------------------------

  /// Update mission progress after a game is completed.
  ///
  /// Should be called with the [GameRecord] from the completed game.
  /// Updates both daily and weekly missions, then persists.
  void onGameComplete(GameRecord record) {
    // Refresh first in case date changed
    refreshIfNeeded();

    state = _service.checkProgress(state, record);
    _persist();
  }

  /// Reset streak-type missions (called when a game is lost).
  void onGameLost() {
    // Reset streak missions' current progress to 0
    final updatedDaily = state.daily.map((m) {
      if (m.type == MissionType.streak && !m.completed) {
        return m.copyWith(current: 0);
      }
      return m;
    }).toList();

    final updatedWeekly = state.weekly.map((m) {
      if (m.type == MissionType.streak && !m.completed) {
        return m.copyWith(current: 0);
      }
      return m;
    }).toList();

    state = state.copyWith(daily: updatedDaily, weekly: updatedWeekly);
    _persist();
  }

  // -------------------------------------------------------------------------
  // Reward claiming
  // -------------------------------------------------------------------------

  /// Claim the reward for a specific mission by id.
  ///
  /// Returns the XP reward amount, or 0 if not claimable.
  int claimMission(String missionId) {
    // Search in daily missions
    for (int i = 0; i < state.daily.length; i++) {
      if (state.daily[i].id == missionId) {
        final mission = state.daily[i];
        final xp = _service.claimReward(mission);
        if (xp > 0) {
          final updated = List<Mission>.from(state.daily);
          updated[i] = mission.copyWith(claimed: true);
          state = state.copyWith(daily: updated);
          _persist();
        }
        return xp;
      }
    }

    // Search in weekly missions
    for (int i = 0; i < state.weekly.length; i++) {
      if (state.weekly[i].id == missionId) {
        final mission = state.weekly[i];
        final xp = _service.claimReward(mission);
        if (xp > 0) {
          final updated = List<Mission>.from(state.weekly);
          updated[i] = mission.copyWith(claimed: true);
          state = state.copyWith(weekly: updated);
          _persist();
        }
        return xp;
      }
    }

    return 0;
  }

  // -------------------------------------------------------------------------
  // Persistence
  // -------------------------------------------------------------------------

  Future<void> _persist() async {
    final storage = _ref.read(storageServiceProvider);
    await storage.saveMissionsJson(state.toJson());
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

/// Provider for the mission notifier.
///
/// Usage:
/// ```dart
/// final missions = ref.watch(missionProvider);
/// ref.read(missionProvider.notifier).onGameComplete(record);
/// final xp = ref.read(missionProvider.notifier).claimMission(id);
/// ```
final missionProvider =
    StateNotifierProvider<MissionNotifier, MissionSet>((ref) {
  return MissionNotifier(ref);
});
