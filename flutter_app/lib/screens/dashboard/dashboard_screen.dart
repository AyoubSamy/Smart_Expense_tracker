import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_expense_tracker/core/theme/app_colors.dart';
import 'package:smart_expense_tracker/core/utils/currency_formatter.dart';
import 'package:smart_expense_tracker/core/utils/date_helpers.dart';
import 'package:smart_expense_tracker/models/category.dart';
import 'package:smart_expense_tracker/models/expense.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/providers/expense_provider.dart';
import 'package:smart_expense_tracker/providers/theme_provider.dart';
import 'package:smart_expense_tracker/services/expense_service.dart';
import 'package:smart_expense_tracker/widgets/budget_progress_bar.dart';
import 'package:smart_expense_tracker/widgets/expense_card.dart';
import 'package:smart_expense_tracker/widgets/stat_card.dart';

/// Dashboard — the main home tab shown after login.
/// Shows: greeting, monthly budget card, quick stats row, and recent expenses.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final userAsync = ref.watch(userProfileProvider);
    final expensesAsync = ref.watch(expensesStreamProvider);
    final budget = ref.watch(monthlyBudgetProvider);
    final currency = ref.watch(currencyProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(expensesStreamProvider),
        child: CustomScrollView(
          slivers: [
            // ── Greeting AppBar ──────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: isDark
                  ? AppColors.backgroundDark
                  : AppColors.backgroundLight,
              title: userAsync.when(
                data: (profile) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${profile?.firstName ?? 'there'} 👋',
                      style: theme.textTheme.headlineMedium,
                    ),
                    Text(
                      DateHelpers.formatFull(DateTime.now()),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                loading: () => const Text('Loading...'),
                error: (_, __) => const Text('Dashboard'),
              ),
              actions: [
                // Theme toggle
                IconButton(
                  icon: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  ),
                  onPressed: () =>
                      ref.read(themeNotifierProvider.notifier).toggleDarkMode(),
                ),
                // Notification bell
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
              ],
            ),

            // ── Body ─────────────────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: expensesAsync.when(
                data: (expenses) => _buildBody(
                  context, ref, expenses, budget, currency, isDark,
                ),
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: Center(child: Text('Error: $e')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverList _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<Expense> expenses,
    double budget,
    String currency,
    bool isDark,
  ) {
    // Compute monthly stats
    final now = DateTime.now();
    final monthlyExpenses = expenses.where(
      (e) => DateHelpers.isSameMonth(e.date, now),
    ).toList();
    final monthlyTotal = monthlyExpenses.fold(0.0, (s, e) => s + e.amount);

    // Weekly total
    final weekStart = DateHelpers.startOfCurrentWeek();
    final weeklyTotal = expenses
        .where((e) => e.date.isAfter(weekStart))
        .fold(0.0, (s, e) => s + e.amount);

    // Top category this month
    final categoryTotals = <String, double>{};
    for (final e in monthlyExpenses) {
      categoryTotals[e.categoryId] =
          (categoryTotals[e.categoryId] ?? 0) + e.amount;
    }
    final topCategoryId = categoryTotals.isEmpty
        ? null
        : categoryTotals.entries
            .reduce((a, b) => a.value > b.value ? a : b)
            .key;

    final recentExpenses = expenses.take(5).toList();

    return SliverList(
      delegate: SliverChildListDelegate([
        const SizedBox(height: 16),

        // ── Monthly Budget Card ────────────────────────────────────────────
        _buildBudgetCard(context, monthlyTotal, budget, currency, isDark),
        const SizedBox(height: 20),

        // ── Quick Stats Row ────────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'This Week',
                value: CurrencyFormatter.formatCompact(weeklyTotal, currency),
                icon: Icons.calendar_view_week_outlined,
                iconColor: AppColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'This Month',
                value: CurrencyFormatter.formatCompact(monthlyTotal, currency),
                icon: Icons.calendar_month_outlined,
                iconColor: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Top Category',
                value: topCategoryId != null
                    ? _categoryEmoji(topCategoryId)
                    : '—',
                subtitle: topCategoryId != null
                    ? _categoryName(topCategoryId)
                    : 'None yet',
                icon: Icons.category_outlined,
                iconColor: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Recent Expenses ────────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Expenses', style: Theme.of(context).textTheme.titleLarge),
            TextButton(
              onPressed: () => context.go('/home/expenses'),
              child: const Text('See all'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        if (recentExpenses.isEmpty)
          _buildEmptyState(context)
        else
          ...recentExpenses.map(
            (e) => ExpenseCard(
              expense: e,
              categoryIcon: _categoryEmoji(e.categoryId),
              categoryColor: Category.colorForId(e.categoryId),
            ),
          ),
        const SizedBox(height: 100), // FAB spacing
      ]),
    );
  }

  Widget _buildBudgetCard(BuildContext context, double spent, double budget,
      String currency, bool isDark) {
    final theme = Theme.of(context);
    final hasBudget = budget > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF9D50BB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Budget',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.formatAmount(spent, currency),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
          if (hasBudget) ...[
            const SizedBox(height: 4),
            Text(
              'of ${CurrencyFormatter.formatAmount(budget, currency)}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 16),
            BudgetProgressBar(spent: spent, budget: budget),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'No budget set — tap Settings to add one',
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            const Text('🧾', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'No expenses yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Tap + to log your first expense',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  /// Returns the emoji for a given category ID.
  String _categoryEmoji(String id) {
    const map = {
      'food': '🍔', 'transport': '🚗', 'housing': '🏠', 'health': '💊',
      'entertainment': '🎬', 'shopping': '🛍️', 'education': '📚',
      'savings': '💰', 'other': '📦',
    };
    return map[id] ?? '📦';
  }

  /// Returns the display name for a category ID.
  String _categoryName(String id) {
    final cat = Category.defaults.firstWhere(
      (c) => c.id == id,
      orElse: () => Category.defaults.last,
    );
    return cat.name;
  }
}
