import 'package:cloud_firestore/cloud_firestore.dart';

/// Data model representing a user's profile stored in Firestore.
/// Maps to the users/{userId} document.
class UserProfile {
  /// Firebase Auth UID
  final String uid;

  /// User's display name
  final String displayName;

  /// User's email address
  final String email;

  /// URL to the user's profile photo (from Google or Firebase Storage)
  final String? photoUrl;

  /// Preferred currency code (default: 'MAD')
  final String currency;

  /// Monthly budget limit (0 = no limit)
  final double monthlyBudget;

  /// Whether dark mode is enabled
  final bool darkMode;

  /// When the user account was created
  final DateTime createdAt;

  /// Latest FCM push notification token
  final String? fcmToken;

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.currency = 'MAD',
    this.monthlyBudget = 0,
    this.darkMode = false,
    required this.createdAt,
    this.fcmToken,
  });

  /// Creates a [UserProfile] from a Firestore document snapshot.
  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      displayName: data['displayName'] as String? ?? 'User',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      currency: data['currency'] as String? ?? 'MAD',
      monthlyBudget: (data['monthlyBudget'] as num?)?.toDouble() ?? 0,
      darkMode: data['darkMode'] as bool? ?? false,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      fcmToken: data['fcmToken'] as String?,
    );
  }

  /// Converts this [UserProfile] to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'currency': currency,
      'monthlyBudget': monthlyBudget,
      'darkMode': darkMode,
      'createdAt': Timestamp.fromDate(createdAt),
      'fcmToken': fcmToken,
    };
  }

  /// Returns a copy of this profile with the given fields replaced.
  UserProfile copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoUrl,
    String? currency,
    double? monthlyBudget,
    bool? darkMode,
    DateTime? createdAt,
    String? fcmToken,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      currency: currency ?? this.currency,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      darkMode: darkMode ?? this.darkMode,
      createdAt: createdAt ?? this.createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  /// Returns the first name portion of [displayName].
  String get firstName => displayName.split(' ').first;

  @override
  String toString() =>
      'UserProfile(uid: $uid, displayName: $displayName, email: $email)';
}
