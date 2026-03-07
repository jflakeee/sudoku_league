/// Auth Service (P3-01) — STUB
///
/// Abstract interface for authentication.
/// Concrete implementations will use Firebase Auth with
/// Google Sign-In and Apple Sign-In providers.
///
/// STATUS: Only [LocalAuthService] (guest mode) is implemented.
/// Requires Phase 3 Firebase Auth integration.

import '../models/user_profile.dart';

/// Authentication state.
enum AuthState {
  /// Not initialized yet.
  unknown,

  /// Authenticated with a provider.
  authenticated,

  /// Using app as guest (no auth).
  guest,
}

/// Abstract authentication service.
abstract class AuthService {
  /// Current auth state.
  AuthState get authState;

  /// Current user profile (guest profile if not authenticated).
  UserProfile get currentUser;

  /// Sign in with Google.
  Future<UserProfile?> signInWithGoogle();

  /// Sign in with Apple.
  Future<UserProfile?> signInWithApple();

  /// Sign out.
  Future<void> signOut();

  /// Link guest account to authenticated account.
  Future<bool> linkAccount();

  /// Delete account and all data.
  Future<void> deleteAccount();
}

/// Local-only auth service (guest mode).
///
/// Used when Firebase is not configured (Phase 1-2).
class LocalAuthService implements AuthService {
  UserProfile _user = UserProfile.guest();

  @override
  AuthState get authState => AuthState.guest;

  @override
  UserProfile get currentUser => _user;

  @override
  Future<UserProfile?> signInWithGoogle() async => null;

  @override
  Future<UserProfile?> signInWithApple() async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<bool> linkAccount() async => false;

  @override
  Future<void> deleteAccount() async {}

  /// Update the local profile.
  void updateProfile(UserProfile profile) {
    _user = profile;
  }
}
