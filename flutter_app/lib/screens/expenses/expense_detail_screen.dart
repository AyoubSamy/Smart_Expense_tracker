import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_expense_tracker/core/theme/app_colors.dart';
import 'package:smart_expense_tracker/core/utils/currency_formatter.dart';
import 'package:smart_expense_tracker/core/utils/date_helpers.dart';
import 'package:smart_expense_tracker/models/category.dart';
import 'package:smart_expense_tracker/providers/expense_provider.dart';
import 'package:smart_expense_tracker/providers/theme_provider.dart';

/// Shows detailed information for a single expense.
class ExpenseDetailScreen extends ConsumerWidget {
  final String expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currency = ref.watch(currencyProvider);
    final expensesAsync = ref.watch(expensesStreamProvider);

    return expensesAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
      data: (expenses) {
        final expense = expenses.firstWhere(
          (e) => e.id == expenseId,
          orElse: () => expenses.first,
        );
        final category = Category.defaults.firstWhere(
          (c) => c.id == expense.categoryId,
          orElse: () => Category.defaults.last,
        );
        final color = Category.colorForId(expense.categoryId);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Detail'),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: AppColors.error,
                onPressed: () => _confirmDelete(context, ref, expense.id),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Category + Amount Hero ─────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Text(category.icon,
                          style: const TextStyle(fontSize: 52)),
                      const SizedBox(height: 12),
                      Text(
                        CurrencyFormatter.formatAmount(
                            expense.amount, expense.currency),
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        expense.title,
                        style: theme.textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          category.name,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Details Table ──────────────────────────────────────────
                _buildDetailRow(
                  context,
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: DateHelpers.formatFull(expense.date),
                  isDark: isDark,
                ),
                _buildDetailRow(
                  context,
                  icon: Icons.access_time_outlined,
                  label: 'Created',
                  value: DateHelpers.formatFull(expense.createdAt),
                  isDark: isDark,
                ),
                if (expense.isRecurring)
                  _buildDetailRow(
                    context,
                    icon: Icons.repeat_outlined,
                    label: 'Type',
                    value: '🔄 Recurring monthly',
                    isDark: isDark,
                  ),
                if (expense.note != null && expense.note!.isNotEmpty)
                  _buildDetailRow(
                    context,
                    icon: Icons.notes_outlined,
                    label: 'Note',
                    value: expense.note!,
                    isDark: isDark,
                  ),

                // ── Receipt Photo ──────────────────────────────────────────
                if (expense.receiptUrl != null) ...[
                  const SizedBox(height: 16),
                  Text('Receipt', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      expense.receiptUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.broken_image_outlined,
                        size: 48,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Builds a single info row with icon, label, and value.
  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  /// Shows a confirmation dialog before deleting the expense.
  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String expenseId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(expenseNotifierProvider.notifier).deleteExpense(expenseId);
      if (context.mounted) context.pop();
    }
  }
}
