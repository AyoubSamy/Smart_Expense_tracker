import 'package:flutter/foundation.dart' show kIsWeb;

/// App-wide constants for Smart Expense Tracker.
/// Update [chatbotApiBaseUrl] to match your running FastAPI server.
class AppConstants {
  AppConstants._(); // Non-instantiable utility class

  // ── API ─────────────────────────────────────────────────────────────────────
  /// Base URL of the FinBot FastAPI chatbot server.
  /// - Web (Chrome): 'http://localhost:8000'
  /// - Android emulator: 'http://10.0.2.2:8000'
  /// - Physical device (local network): 'http://192.168.x.x:8000'
  /// - Production: 'https://your-api.com'
  static const String chatbotApiBaseUrl =
      kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';

  /// Timeout duration in seconds for API requests
  static const int apiTimeoutSeconds = 30;

  // ── Firestore Collections ──────────────────────────────────────────────────
  static const String usersCollection = 'users';
  static const String expensesCollection = 'expenses';
  static const String categoriesCollection = 'categories';

  // ── App Settings ──────────────────────────────────────────────────────────
  /// Default currency code
  static const String defaultCurrency = 'MAD';

  /// Available currencies for the selector
  static const List<String> availableCurrencies = ['MAD', 'EUR', 'USD', 'GBP'];

  /// SharedPreferences keys
  static const String prefDarkMode = 'pref_dark_mode';
  static const String prefCurrency = 'pref_currency';
  static const String prefMonthlyBudget = 'pref_monthly_budget';
  static const String prefNotificationsEnabled = 'pref_notifications_enabled';

  // ── Notification IDs ───────────────────────────────────────────────────────
  static const int notifExpenseLoggedId = 1;
  static const int notifBudgetAlertId = 2;
  static const int notifDailyReminderId = 3;
  static const String notifChannelId = 'expense_tracker_channel';
  static const String notifChannelName = 'Expense Tracker';

  // ── Budget Alert Thresholds ────────────────────────────────────────────────
  /// Show "80% used" alert at this ratio
  static const double budgetWarnThreshold = 0.8;

  /// Show "100% exceeded" alert at this ratio
  static const double budgetExceededThreshold = 1.0;

  // ── App Info ───────────────────────────────────────────────────────────────
  static const String appName = 'Smart Expense Tracker';
  static const String appVersion = '1.0.0';
  static const String poweredBy = 'Powered by FinBot 🤖';
}
