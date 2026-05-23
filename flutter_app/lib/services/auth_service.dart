import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_expense_tracker/core/constants/app_constants.dart';
import 'package:smart_expense_tracker/models/category.dart';
import 'package:smart_expense_tracker/models/user_profile.dart';

import 'package:flutter/foundation.dart' show kIsWeb;

/// Handles all authentication flows: Google Sign-In and email/password.
/// Also manages user document creation in Firestore.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? '347401897372-72faksjsagpd1a4l0ivua9fde8igsbuj.apps.googleusercontent.com' : null,
  );

  /// Returns the currently signed-in [User], or null if not authenticated.
  User? get currentUser => _auth.currentUser;

  /// Stream of [User?] for listening to auth state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Google Sign-In ─────────────────────────────────────────────────────────

  /// Signs in with Google and creates/updates the Firestore user document.
  /// Returns the [UserCredential] on success, null if the user cancelled.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger the Google sign-in flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User cancelled

      // Obtain the auth details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final userCredential =
          await _auth.signInWithCredential(credential);

      // Create or update the user's Firestore document
      await _upsertUserDocument(userCredential.user!);

      return userCredential;
    } catch (e) {
      throw Exception('Google Sign-In failed: ${e.toString()}');
    }
  }

  // ── Email / Password ───────────────────────────────────────────────────────

  /// Registers a new user with email and password.
  /// Also creates the Firestore user document.
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Set the display name on the Firebase Auth user
      await userCredential.user!.updateDisplayName(displayName);

      // Create the Firestore user document
      await _upsertUserDocument(userCredential.user!);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e.code));
    }
  }

  /// Signs in with email and password.
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Update last-login fields
      await _upsertUserDocument(userCredential.user!);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(_friendlyAuthError(e.code));
    }
  }

  /// Signs out from Firebase and Google.
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore Google Sign-In errors if not signed in via Google or not initialized
    }
    await _auth.signOut();
  }

  // ── Firestore User Document ────────────────────────────────────────────────

  /// Creates or updates the user document and seeds categories on first login.
  Future<void> _upsertUserDocument(User user) async {
    final userRef = _db
        .collection(AppConstants.usersCollection)
        .doc(user.uid);

    final docSnapshot = await userRef.get();
    final isFirstLogin = !docSnapshot.exists;

    final now = DateTime.now();
    final profileData = {
      'displayName': user.displayName ?? 'User',
      'email': user.email ?? '',
      'photoUrl': user.photoURL,
      'currency': 'MAD',
      'monthlyBudget': 0,
      'darkMode': false,
      'createdAt': isFirstLogin ? Timestamp.fromDate(now) : FieldValue.serverTimestamp(),
      // fcmToken will be updated by NotificationService after login
    };

    if (isFirstLogin) {
      // Create the document
      await userRef.set(profileData);
      // Seed the default categories
      await _seedDefaultCategories();
    } else {
      // Update only mutable fields (preserve existing preferences)
      await userRef.update({
        'displayName': user.displayName ?? 'User',
        'email': user.email ?? '',
        'photoUrl': user.photoURL,
      });
    }
  }

  /// Fetches the [UserProfile] for [userId] from Firestore.
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final doc = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();
      if (!doc.exists) return null;
      return UserProfile.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to load user profile: ${e.toString()}');
    }
  }

  /// Updates the [UserProfile] fields in Firestore.
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update(data);
    } catch (e) {
      throw Exception('Failed to update profile: ${e.toString()}');
    }
  }

  // ── Category Seeding ───────────────────────────────────────────────────────

  /// Seeds the global 'categories' collection with the default categories.
  /// Called only on first login to avoid duplicate writes.
  Future<void> _seedDefaultCategories() async {
    final batch = _db.batch();
    for (final category in Category.defaults) {
      final ref = _db
          .collection(AppConstants.categoriesCollection)
          .doc(category.id);
      // Only seed if the document doesn't exist yet
      final existing = await ref.get();
      if (!existing.exists) {
        batch.set(ref, category.toFirestore());
      }
    }
    await batch.commit();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Maps Firebase Auth error codes to user-friendly messages.
  String _friendlyAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
