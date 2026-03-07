/// User Profile model (P3-01)
///
/// Represents a user's profile data for Firebase Auth integration.
/// Supports guest mode (no auth) and authenticated mode.
///
/// Note: XP and level are managed by [UserXp] — not duplicated here.

import '../constants/game_constants.dart';

class UserProfile {
  final String? uid;
  final String displayName;
  final String? photoURL;
  final String? email;
  final String? activeTitle;
  final DateTime createdAt;
  final DateTime? lastSyncAt;
  final bool isGuest;

  const UserProfile({
    this.uid,
    this.displayName = kGuestDisplayName,
    this.photoURL,
    this.email,
    this.activeTitle,
    required this.createdAt,
    this.lastSyncAt,
    this.isGuest = true,
  });

  factory UserProfile.guest() => UserProfile(
        createdAt: DateTime.now(),
      );

  UserProfile copyWith({
    String? uid,
    String? displayName,
    String? photoURL,
    String? email,
    String? activeTitle,
    DateTime? lastSyncAt,
    bool? isGuest,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      email: email ?? this.email,
      activeTitle: activeTitle ?? this.activeTitle,
      createdAt: createdAt,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'photoURL': photoURL,
        'email': email,
        'activeTitle': activeTitle,
        'createdAt': createdAt.toIso8601String(),
        'lastSyncAt': lastSyncAt?.toIso8601String(),
        'isGuest': isGuest,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String?,
      displayName: json['displayName'] as String? ?? kGuestDisplayName,
      photoURL: json['photoURL'] as String?,
      email: json['email'] as String?,
      activeTitle: json['activeTitle'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      lastSyncAt: json['lastSyncAt'] != null
          ? DateTime.parse(json['lastSyncAt'] as String)
          : null,
      isGuest: json['isGuest'] as bool? ?? true,
    );
  }
}
