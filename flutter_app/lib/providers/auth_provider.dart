import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_expense_tracker/models/user_profile.dart';
import 'package:smart_expense_tracker/services/auth_service.dart';
import 'package:smart_expense_tracker/services/notification_service.dart';

// ── Service Providers ──────────────────────────────────────────────────────

/// Provides the singleton [AuthService] instance.
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Provides the singleton [NotificationService] instance.
final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());

// ── Auth State Stream ──────────────────────────────────────────────────────

/// Streams the current Firebase [User?]. Null means not authenticated.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ── User Profile ───────────────────────────────────────────────────────────

/// Fetches and caches the [UserProfile] for the currently signed-in user.
/// Returns null if no user is authenticated.
final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authState = await ref.watch(authStateProvider.future);
  if (authState == null) return null;

  final authService = ref.watch(authServiceProvider);
  return authService.getUserProfile(authState.uid);
});

// ── Auth Actions Notifier ──────────────────────────────────────────────────

/// State for async auth operations (loading / error / idle).
class AuthState {
  final bool isLoading;
  final String? error;

  const AuthState({this.isLoading = false, this.error});
}

/// Notifier that exposes sign-in, register, and sign-out actions.
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  final NotificationService _notificationService;

  AuthNotifier(this._authService, this._notificationService)
      : super(const AuthState());

  /// Signs in with Google. On success, saves FCM token.
  Future<bool> signInWithGoogle() async {
    state = const AuthState(isLoading: true);
    try {
      final credential = await _authService.signInWithGoogle();
      if (credential == null) {
        state = const AuthState(); // Cancelled
        return false;
      }
      await _notificationService.saveTokenToFirestore(credential.user!.uid);
      state = const AuthState();
      return true;
    } catch (e) {
      state = AuthState(error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  /// Registers with email/password. On success, saves FCM token.
  Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AuthState(isLoading: true);
    try {
      final credential = await _authService.registerWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      await _notificationService.saveTokenToFirestore(credential.user!.uid);
      state = const AuthState();
      return true;
    } catch (e) {
      state = AuthState(error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  /// Signs in with email and password.
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthState(isLoading: true);
    try {
      final credential = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      await _notificationService.saveTokenToFirestore(credential.user!.uid);
      state = const AuthState();
      return true;
    } catch (e) {
      state = AuthState(error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  /// Signs out from Firebase and Google.
  Future<void> signOut() async {
    state = const AuthState(isLoading: true);
    try {
      await _authService.signOut();
      state = const AuthState();
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  /// Clears any error state.
  void clearError() => state = const AuthState();
}

/// Provider for [AuthNotifier].
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ref.watch(notificationServiceProvider),
  );
});
