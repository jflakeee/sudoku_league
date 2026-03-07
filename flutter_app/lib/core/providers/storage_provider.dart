/// Storage Service Provider
///
/// Manages Hive box initialization and provides CRUD operations for
/// game saves, history records, stats, achievements, and user XP.
/// Mirrors the web app's storage.js key structure.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../constants/game_constants.dart';
import '../models/board.dart';
import '../models/game_record.dart';
import '../models/stats.dart';
import '../models/user_xp.dart';

// ---------------------------------------------------------------------------
// Hive box / key constants
// ---------------------------------------------------------------------------

/// Single Hive box name for all game data.
const String _boxName = 'sudoku_data';

/// Storage keys — matching web app's storage.js conventions.
const String kKeyCurrentGame = 'sudoku_currentGame';
const String kKeyStats = 'sudoku_stats';
const String kKeyStatsTimeAttack = 'sudoku_stats_timeAttack';
const String kKeySettings = 'sudoku_settings';
const String kKeyGameHistory = 'sudoku_gameHistory';
const String kKeyAchievements = 'sudoku_achievements';
const String kKeyUserXP = 'sudoku_userXP';
const String kKeyDailyChallenge = 'sudoku_dailyChallenge';
const String kKeyWeekly = 'sudoku_weekly';
const String kKeyActiveTitle = 'sudoku_activeTitle';
const String kKeyMissions = 'sudoku_missions';
const String kKeyVersion = 'sudoku_version';

// ---------------------------------------------------------------------------
// StorageService
// ---------------------------------------------------------------------------

/// Provides low-level Hive-backed persistence for all game data.
class StorageService {
  late final Box<String> _box;

  /// Whether the service has been initialized.
  bool _initialized = false;

  /// Initialize the Hive box. Must be called once at app startup.
  Future<void> init() async {
    if (_initialized) return;
    _box = await Hive.openBox<String>(_boxName);
    _initialized = true;
  }

  // -------------------------------------------------------------------------
  // Generic helpers
  // -------------------------------------------------------------------------

  /// Read a JSON map from a key, or null if not found.
  Map<String, dynamic>? _readJson(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Read a JSON list from a key, or null if not found.
  List<dynamic>? _readJsonList(String key) {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Write a JSON-encodable value.
  Future<void> _writeJson(String key, Object value) async {
    await _box.put(key, jsonEncode(value));
  }

  /// Delete a key.
  Future<void> _delete(String key) async {
    await _box.delete(key);
  }

  // -------------------------------------------------------------------------
  // Current Game (save / load / delete)
  // -------------------------------------------------------------------------

  /// Save the current game board state.
  Future<void> saveGame(Board board) async {
    await _writeJson(kKeyCurrentGame, board.toJson());
  }

  /// Load a previously saved game, or null if none exists.
  Board? loadGame() {
    final json = _readJson(kKeyCurrentGame);
    if (json == null) return null;
    try {
      return Board.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Whether a saved game exists.
  bool hasSavedGame() {
    return _box.containsKey(kKeyCurrentGame);
  }

  /// Delete the saved game.
  Future<void> deleteSavedGame() async {
    await _delete(kKeyCurrentGame);
  }

  // -------------------------------------------------------------------------
  // Stats
  // -------------------------------------------------------------------------

  /// Load classic-mode stats.
  Stats loadStats() {
    final json = _readJson(kKeyStats);
    if (json == null) return Stats.defaults();
    try {
      return Stats.fromJson(json);
    } catch (_) {
      return Stats.defaults();
    }
  }

  /// Save classic-mode stats.
  Future<void> saveStats(Stats stats) async {
    await _writeJson(kKeyStats, stats.toJson());
  }

  /// Load time-attack stats.
  Stats loadTimeAttackStats() {
    final json = _readJson(kKeyStatsTimeAttack);
    if (json == null) return Stats.defaults();
    try {
      return Stats.fromJson(json);
    } catch (_) {
      return Stats.defaults();
    }
  }

  /// Save time-attack stats.
  Future<void> saveTimeAttackStats(Stats stats) async {
    await _writeJson(kKeyStatsTimeAttack, stats.toJson());
  }

  // -------------------------------------------------------------------------
  // Game History (max 200 records)
  // -------------------------------------------------------------------------

  /// Load all game history records.
  List<GameRecord> loadHistory() {
    final list = _readJsonList(kKeyGameHistory);
    if (list == null) return [];
    try {
      return list
          .map((e) => GameRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Add a game record. Trims to [kMaxHistoryRecords].
  Future<void> addHistoryRecord(GameRecord record) async {
    final records = loadHistory();
    records.insert(0, record);
    if (records.length > kMaxHistoryRecords) {
      records.removeRange(kMaxHistoryRecords, records.length);
    }
    await _writeJson(
      kKeyGameHistory,
      records.map((r) => r.toJson()).toList(),
    );
  }

  /// Clear all history records.
  Future<void> clearHistory() async {
    await _delete(kKeyGameHistory);
  }

  // -------------------------------------------------------------------------
  // User XP
  // -------------------------------------------------------------------------

  /// Load user XP data.
  UserXp loadUserXP() {
    final json = _readJson(kKeyUserXP);
    if (json == null) return const UserXp();
    try {
      return UserXp.fromJson(json);
    } catch (_) {
      return const UserXp();
    }
  }

  /// Save user XP data.
  Future<void> saveUserXP(UserXp xp) async {
    await _writeJson(kKeyUserXP, xp.toJson());
  }

  // -------------------------------------------------------------------------
  // Achievements
  // -------------------------------------------------------------------------

  /// Load achievements map: { achievementId: unlockedAtTimestamp }.
  Map<String, String> loadAchievements() {
    final json = _readJson(kKeyAchievements);
    if (json == null) return {};
    try {
      return json.map((k, v) => MapEntry(k, v.toString()));
    } catch (_) {
      return {};
    }
  }

  /// Save achievements map.
  Future<void> saveAchievements(Map<String, String> achievements) async {
    await _writeJson(kKeyAchievements, achievements);
  }

  // -------------------------------------------------------------------------
  // Settings (raw JSON — SettingsNotifier manages typed conversion)
  // -------------------------------------------------------------------------

  /// Load raw settings JSON.
  Map<String, dynamic>? loadSettingsJson() {
    return _readJson(kKeySettings);
  }

  /// Save raw settings JSON.
  Future<void> saveSettingsJson(Map<String, dynamic> json) async {
    await _writeJson(kKeySettings, json);
  }

  // -------------------------------------------------------------------------
  // Active Title
  // -------------------------------------------------------------------------

  /// Load the active title key.
  String? loadActiveTitle() {
    return _box.get(kKeyActiveTitle);
  }

  /// Save the active title key.
  Future<void> saveActiveTitle(String title) async {
    await _box.put(kKeyActiveTitle, title);
  }

  // -------------------------------------------------------------------------
  // Daily Challenge
  // -------------------------------------------------------------------------

  /// Load daily challenge data (raw JSON).
  Map<String, dynamic>? loadDailyChallenge() {
    return _readJson(kKeyDailyChallenge);
  }

  /// Save daily challenge data.
  Future<void> saveDailyChallenge(Map<String, dynamic> data) async {
    await _writeJson(kKeyDailyChallenge, data);
  }

  // -------------------------------------------------------------------------
  // Missions
  // -------------------------------------------------------------------------

  /// Load missions data (raw JSON).
  Map<String, dynamic>? loadMissionsJson() {
    return _readJson(kKeyMissions);
  }

  /// Save missions data.
  Future<void> saveMissionsJson(Map<String, dynamic> data) async {
    await _writeJson(kKeyMissions, data);
  }
}

// ---------------------------------------------------------------------------
// Riverpod Provider
// ---------------------------------------------------------------------------

/// Provider for the [StorageService] singleton.
///
/// The service must be initialized before use. Typically done in main.dart:
/// ```dart
/// final storage = StorageService();
/// await storage.init();
/// runApp(ProviderScope(
///   overrides: [storageServiceProvider.overrideWithValue(storage)],
///   child: ...,
/// ));
/// ```
final storageServiceProvider = Provider<StorageService>((ref) {
  // Default instance — should be overridden with an initialized one at startup.
  return StorageService();
});
