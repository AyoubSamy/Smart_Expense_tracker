import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_expense_tracker/models/expense.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/services/expense_service.dart';

// ── Service Provider ───────────────────────────────────────────────────────

/// Provides the singleton [ExpenseService] instance.
final expenseServiceProvider =
    Provider<ExpenseService>((ref) => ExpenseService());

// ── Live Expenses Stream ───────────────────────────────────────────────────

/// Streams the real-time list of expenses for the authenticated user.
/// Automatically updates when Firestore data changes.
final expensesStreamProvider = StreamProvider<List<Expense>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return ref.watch(expenseServiceProvider).expensesStream(user.uid);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ── Selected Month ─────────────────────────────────────────────────────────

/// The currently selected month for stats/dashboard views.
final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

// ── Filtered Expenses ──────────────────────────────────────────────────────

/// Search query string for the expense list filter.
final expenseSearchProvider = StateProvider<String>((ref) => '');

/// Selected category filter ('all' = no filter).
final expenseCategoryFilterProvider = StateProvider<String>((ref) => 'all');

/// Filtered list of expenses based on search + category filter.
final filteredExpensesProvider = Provider<List<Expense>>((ref) {
  final expensesAsync = ref.watch(expensesStreamProvider);
  final search = ref.watch(expenseSearchProvider).toLowerCase();
  final categoryFilter = ref.watch(expenseCategoryFilterProvider);

  return expensesAsync.when(
    data: (expenses) {
      return expenses.where((e) {
        final matchesSearch = search.isEmpty ||
            e.title.toLowerCase().contains(search) ||
            e.categoryId.toLowerCase().contains(search);
        final matchesCategory =
            categoryFilter == 'all' || e.categoryId == categoryFilter;
        return matchesSearch && matchesCategory;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// ── Expense Actions Notifier ───────────────────────────────────────────────

/// State for async expense operations.
class ExpenseOperationState {
  final bool isLoading;
  final String? error;
  final bool success;

  const ExpenseOperationState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });
}

/// Notifier exposing add, update, and delete expense operations.
class ExpenseNotifier extends StateNotifier<ExpenseOperationState> {
  final ExpenseService _service;
  final String _userId;

  ExpenseNotifier(this._service, this._userId)
      : super(const ExpenseOperationState());

  /// Adds a new [expense] to Firestore.
  Future<bool> addExpense(Expense expense) async {
    state = const ExpenseOperationState(isLoading: true);
    try {
      await _service.addExpense(_userId, expense);
      state = const ExpenseOperationState(success: true);
      return true;
    } catch (e) {
      state = ExpenseOperationState(
          error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  /// Updates an existing [expense] in Firestore.
  Future<bool> updateExpense(Expense expense) async {
    state = const ExpenseOperationState(isLoading: true);
    try {
      await _service.updateExpense(_userId, expense);
      state = const ExpenseOperationState(success: true);
      return true;
    } catch (e) {
      state = ExpenseOperationState(
          error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  /// Deletes expense with [expenseId] from Firestore.
  Future<bool> deleteExpense(String expenseId) async {
    state = const ExpenseOperationState(isLoading: true);
    try {
      await _service.deleteExpense(_userId, expenseId);
      state = const ExpenseOperationState(success: true);
      return true;
    } catch (e) {
      state = ExpenseOperationState(
          error: e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  /// Uploads a receipt photo to Firebase Storage and returns the URL.
  Future<String?> uploadReceipt(File imageFile) async {
    try {
      return await _service.uploadReceiptPhoto(_userId, imageFile);
    } catch (e) {
      state = ExpenseOperationState(
          error: e.toString().replaceFirst('Exception: ', ''));
      return null;
    }
  }

  /// Clears any error or success state.
  void reset() => state = const ExpenseOperationState();
}

/// Provider for [ExpenseNotifier]. Requires an authenticated user.
final expenseNotifierProvider =
    StateNotifierProvider<ExpenseNotifier, ExpenseOperationState>((ref) {
  final authState = ref.watch(authStateProvider);
  final userId = authState.value?.uid ?? '';
  return ExpenseNotifier(ref.watch(expenseServiceProvider), userId);
});
