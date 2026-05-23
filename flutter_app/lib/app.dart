import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/screens/auth/login_screen.dart';
import 'package:smart_expense_tracker/screens/auth/register_screen.dart';
import 'package:smart_expense_tracker/screens/chatbot/chatbot_screen.dart';
import 'package:smart_expense_tracker/screens/dashboard/dashboard_screen.dart';
import 'package:smart_expense_tracker/screens/expenses/add_expense_screen.dart';
import 'package:smart_expense_tracker/screens/expenses/expense_detail_screen.dart';
import 'package:smart_expense_tracker/screens/expenses/expense_list_screen.dart';
import 'package:smart_expense_tracker/screens/home/home_screen.dart';
import 'package:smart_expense_tracker/screens/pdf/pdf_preview_screen.dart';
import 'package:smart_expense_tracker/screens/settings/settings_screen.dart';
import 'package:smart_expense_tracker/screens/splash/splash_screen.dart';
import 'package:smart_expense_tracker/screens/stats/stats_screen.dart';
import 'package:smart_expense_tracker/core/theme/app_theme.dart';
import 'package:smart_expense_tracker/providers/theme_provider.dart';

/// The root widget for Smart Expense Tracker.
/// Sets up [MaterialApp.router] with GoRouter and theme management.
class SmartExpenseApp extends ConsumerWidget {
  const SmartExpenseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(_routerProvider);

    return MaterialApp.router(
      title: 'Smart Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

// ── GoRouter ───────────────────────────────────────────────────────────────

/// GoRouter configuration with auth-guarded redirects.
final _routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      // Still loading — stay on splash
      if (authState.isLoading) return null;

      final isAuthenticated = authState.valueOrNull != null;

      // Redirect from splash depending on authentication state
      if (state.matchedLocation == '/splash') {
        return isAuthenticated ? '/home/dashboard' : '/login';
      }

      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      // Not authenticated → redirect to login (unless already on auth route)
      if (!isAuthenticated && !isAuthRoute) return '/login';

      // Authenticated → don't go back to login/register
      if (isAuthenticated && isAuthRoute) {
        return '/home/dashboard';
      }

      return null; // No redirect needed
    },
    routes: [
      // ── Splash ──────────────────────────────────────────────────────────
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // ── Auth ─────────────────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ── Home Shell (bottom nav) ──────────────────────────────────────────
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          GoRoute(
            path: '/home/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/home/expenses',
            builder: (context, state) => const ExpenseListScreen(),
          ),
          GoRoute(
            path: '/home/stats',
            builder: (context, state) => const StatsScreen(),
          ),
          GoRoute(
            path: '/home/chat',
            builder: (context, state) => const ChatbotScreen(),
          ),
          GoRoute(
            path: '/home/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),

      // ── Expense Actions ──────────────────────────────────────────────────
      GoRoute(
        path: '/add-expense',
        builder: (context, state) => const AddExpenseScreen(),
      ),
      GoRoute(
        path: '/expense/:id',
        builder: (context, state) {
          final expenseId = state.pathParameters['id']!;
          return ExpenseDetailScreen(expenseId: expenseId);
        },
      ),

      // ── PDF Preview ───────────────────────────────────────────────────────
      GoRoute(
        path: '/pdf-preview',
        builder: (context, state) => const PdfPreviewScreen(),
      ),
    ],
  );
});
