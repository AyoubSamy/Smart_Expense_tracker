import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_expense_tracker/core/constants/app_constants.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/services/auth_service.dart';

// ── Theme State ────────────────────────────────────────────────────────────

/// Holds the current [ThemeMode] (system/light/dark).
class ThemeState {
  final ThemeMode themeMode;

  const ThemeState({this.themeMode = ThemeMode.system});

  bool get isDark => themeMode == ThemeMode.dark;
}

// ── Theme Notifier ─────────────────────────────────────────────────────────

/// Manages dark mode toggling, persisting the choice in [SharedPreferences]
/// and syncing it to the user's Firestore document.
class ThemeNotifier extends StateNotifier<ThemeState> {
  final AuthService _authService;
  final Ref _ref;

  ThemeNotifier(this._authService, this._ref)
      : super(const ThemeState()) {
    _loadPersistedTheme();
  }

  /// Loads the saved dark-mode preference from SharedPreferences.
  Future<void> _loadPersistedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(AppConstants.prefDarkMode) ?? false;
    state = ThemeState(themeMode: isDark ? ThemeMode.dark : ThemeMode.light);
  }

  /// Toggles between light and dark mode.
  Future<void> toggleDarkMode() async {
    final newIsDark = !state.isDark;
    state = ThemeState(
        themeMode: newIsDark ? ThemeMode.dark : ThemeMode.light);

    // Persist locally
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefDarkMode, newIsDark);

    // Sync to Firestore (non-blocking)
    _syncToFirestore(newIsDark);
  }

  /// Sets the theme explicitly (e.g. when loading from the user profile).
  Future<void> setDarkMode(bool isDark) async {
    state = ThemeState(themeMode: isDark ? ThemeMode.dark : ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefDarkMode, isDark);
    _syncToFirestore(isDark);
  }

  /// Syncs the dark mode preference to the user's Firestore document.
  Future<void> _syncToFirestore(bool isDark) async {
    try {
      final authState = await _ref.read(authStateProvider.future);
      if (authState != null) {
        await _authService.updateUserProfile(authState.uid, {
          'darkMode': isDark,
        });
      }
    } catch (_) {
      // Sync failure is non-critical
    }
  }
}

/// Provider for [ThemeNotifier].
final themeNotifierProvider =
    StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier(ref.watch(authServiceProvider), ref);
});

/// Convenience provider returning the current [ThemeMode].
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeNotifierProvider).themeMode;
});

// ── Settings Providers ─────────────────────────────────────────────────────

/// The user's selected currency (persisted in SharedPreferences).
final currencyProvider = StateNotifierProvider<CurrencyNotifier, String>((ref) {
  return CurrencyNotifier();
});

class CurrencyNotifier extends StateNotifier<String> {
  CurrencyNotifier() : super(AppConstants.defaultCurrency) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(AppConstants.prefCurrency) ??
        AppConstants.defaultCurrency;
  }

  Future<void> setCurrency(String currency) async {
    state = currency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefCurrency, currency);
  }
}

/// The user's monthly budget (persisted in SharedPreferences).
final monthlyBudgetProvider =
    StateNotifierProvider<MonthlyBudgetNotifier, double>((ref) {
  return MonthlyBudgetNotifier();
});

class MonthlyBudgetNotifier extends StateNotifier<double> {
  MonthlyBudgetNotifier() : super(0) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getDouble(AppConstants.prefMonthlyBudget) ?? 0;
  }

  Future<void> setBudget(double budget) async {
    state = budget;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(AppConstants.prefMonthlyBudget, budget);
  }
}
