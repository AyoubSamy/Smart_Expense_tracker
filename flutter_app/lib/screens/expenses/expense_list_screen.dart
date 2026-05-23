import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_expense_tracker/core/theme/app_colors.dart';
import 'package:smart_expense_tracker/core/utils/date_helpers.dart';
import 'package:smart_expense_tracker/models/category.dart';
import 'package:smart_expense_tracker/models/expense.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/providers/expense_provider.dart';
import 'package:smart_expense_tracker/widgets/category_chip.dart';
import 'package:smart_expense_tracker/widgets/expense_card.dart';

/// Expense list screen — shows all expenses grouped by date.
/// Supports search, category filter, swipe-to-delete, and pull-to-refresh.
class ExpenseListScreen extends ConsumerWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filteredExpenses = ref.watch(filteredExpensesProvider);
    final searchQuery = ref.watch(expenseSearchProvider);
    final categoryFilter = ref.watch(expenseCategoryFilterProvider);
    final expensesAsync = ref.watch(expensesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(112),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              children: [
                // Search bar
                TextField(
                  onChanged: (v) =>
                      ref.read(expenseSearchProvider.notifier).state = v,
                  decoration: InputDecoration(
                    hintText: 'Search expenses...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => ref
                                .read(expenseSearchProvider.notifier)
                                .state = '',
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),

                // Category filter chips
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // "All" chip
                      GestureDetector(
                        onTap: () => ref
                            .read(expenseCategoryFilterProvider.notifier)
                            .state = 'all',
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: categoryFilter == 'all'
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: categoryFilter == 'all'
                                  ? AppColors.primary
                                  : Colors.grey.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            'All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: categoryFilter == 'all'
                                  ? Colors.white
                                  : null,
                            ),
                          ),
                        ),
                      ),
                      // Category chips
                      ...Category.defaults.map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: CategoryChip(
                            category: cat,
                            isSelected: categoryFilter == cat.id,
                            onTap: () => ref
                                .read(expenseCategoryFilterProvider.notifier)
                                .state = cat.id,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (_) {
          if (filteredExpenses.isEmpty) {
            return _buildEmptyState(context, searchQuery, categoryFilter);
          }
          // Group expenses by date label
          final grouped = _groupByDate(filteredExpenses);
          return RefreshIndicator(
            onRefresh: () async => ref.refresh(expensesStreamProvider),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: grouped.length,
              itemBuilder: (context, index) {
                final entry = grouped[index];
                if (entry.isHeader) {
                  // Date group header
                  return Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Text(
                      entry.label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }
                // Expense row with swipe-to-delete
                return _buildDismissibleExpense(context, ref, entry.expense!);
              },
            ),
          );
        },
      ),
    );
  }

  /// Builds a swipe-to-delete expense card with an undo SnackBar.
  Widget _buildDismissibleExpense(
      BuildContext context, WidgetRef ref, Expense expense) {
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 24),
      ),
      confirmDismiss: (_) async {
        // Return true to confirm deletion
        return true;
      },
      onDismissed: (_) {
        // Delete from Firestore
        ref.read(expenseNotifierProvider.notifier).deleteExpense(expense.id);

        // Show undo snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${expense.title} deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                // Re-add the expense
                final authState = ref.read(authStateProvider);
                final userId = authState.value?.uid ?? '';
                if (userId.isNotEmpty) {
                  ref
                      .read(expenseNotifierProvider.notifier)
                      .addExpense(expense);
                }
              },
            ),
          ),
        );
      },
      child: ExpenseCard(
        expense: expense,
        categoryIcon: _categoryEmoji(expense.categoryId),
        categoryColor: Category.colorForId(expense.categoryId),
      ),
    );
  }

  Widget _buildEmptyState(
      BuildContext context, String search, String filter) {
    final isFiltered = search.isNotEmpty || filter != 'all';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(isFiltered ? '🔍' : '🧾',
              style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            isFiltered ? 'No matching expenses' : 'No expenses yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            isFiltered
                ? 'Try adjusting your search or filter'
                : 'Tap + to add your first expense',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  /// Groups a sorted expense list into header + expense rows.
  List<_ListEntry> _groupByDate(List<Expense> expenses) {
    final entries = <_ListEntry>[];
    String? lastLabel;

    for (final expense in expenses) {
      final label = DateHelpers.relativeLabel(expense.date);
      if (label != lastLabel) {
        entries.add(_ListEntry.header(label));
        lastLabel = label;
      }
      entries.add(_ListEntry.expense(expense));
    }

    return entries;
  }

  String _categoryEmoji(String id) {
    const map = {
      'food': '🍔', 'transport': '🚗', 'housing': '🏠', 'health': '💊',
      'entertainment': '🎬', 'shopping': '🛍️', 'education': '📚',
      'savings': '💰', 'other': '📦',
    };
    return map[id] ?? '📦';
  }
}

/// Internal model for the grouped list view.
class _ListEntry {
  final bool isHeader;
  final String label;
  final Expense? expense;

  const _ListEntry.header(this.label)
      : isHeader = true,
        expense = null;

  const _ListEntry.expense(this.expense)
      : isHeader = false,
        label = '';
}
