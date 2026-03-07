/// Sync Service (P3-02) — STUB
///
/// Abstract interface for cloud data synchronization.
/// Handles offline-first pattern with Firestore sync.
///
/// STATUS: Only [LocalSyncService] (no-op) is implemented.
/// Requires Phase 3 Firestore integration.
///
/// Sync strategy (when implemented):
/// 1. Always save to local Hive first
/// 2. When online, push changes to Firestore
/// 3. On conflict, use lastModifiedAt timestamp (latest wins)
/// 4. On first login, upload all local data

import '../models/user_profile.dart';

/// Sync status.
enum SyncStatus {
  /// Not syncing (guest mode or offline).
  idle,

  /// Currently syncing.
  syncing,

  /// Sync completed successfully.
  synced,

  /// Sync failed (will retry).
  error,
}

/// Abstract sync service.
abstract class SyncService {
  /// Current sync status.
  SyncStatus get status;

  /// Last successful sync time.
  DateTime? get lastSyncAt;

  /// Whether cloud sync is enabled.
  bool get isEnabled;

  /// Enable/disable cloud sync.
  Future<void> setEnabled(bool enabled);

  /// Trigger a full sync.
  Future<void> syncNow();

  /// Upload all local data on first login.
  Future<void> uploadLocalData(UserProfile user);

  /// Download cloud data and merge with local.
  Future<void> downloadCloudData(UserProfile user);
}

/// Local-only sync service (no cloud).
///
/// Used when Firebase is not configured (Phase 1-2).
class LocalSyncService implements SyncService {
  @override
  SyncStatus get status => SyncStatus.idle;

  @override
  DateTime? get lastSyncAt => null;

  @override
  bool get isEnabled => false;

  @override
  Future<void> setEnabled(bool enabled) async {}

  @override
  Future<void> syncNow() async {}

  @override
  Future<void> uploadLocalData(UserProfile user) async {}

  @override
  Future<void> downloadCloudData(UserProfile user) async {}
}
