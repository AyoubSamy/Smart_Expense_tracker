import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:smart_expense_tracker/core/constants/app_constants.dart';
import 'package:smart_expense_tracker/models/expense.dart';
import 'package:smart_expense_tracker/models/user_profile.dart';
import 'package:smart_expense_tracker/services/notification_service.dart';

/// Handles all expense CRUD operations against Firestore,
/// plus budget alert checking after each save.
class ExpenseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final NotificationService _notificationService = NotificationService();

  // ── Expense CRUD ──────────────────────────────────────────────────────────

  /// Returns a live stream of all expenses for [userId], ordered by date desc.
  Stream<List<Expense>> expensesStream(String userId) {
    return _db
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.expensesCollection)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(Expense.fromFirestore).toList());
  }

  /// Fetches all expenses for [userId] once (non-streaming).
  Future<List<Expense>> getExpenses(String userId) async {
    try {
      final snapshot = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .orderBy('date', descending: true)
          .get();
      return snapshot.docs.map(Expense.fromFirestore).toList();
    } catch (e) {
      throw Exception('Failed to load expenses: ${e.toString()}');
    }
  }

  /// Fetches a single expense by [expenseId] for [userId].
  Future<Expense?> getExpenseById(String userId, String expenseId) async {
    try {
      final doc = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .doc(expenseId)
          .get();
      if (!doc.exists) return null;
      return Expense.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to load expense: ${e.toString()}');
    }
  }

  /// Adds a new expense to Firestore for [userId].
  /// After saving, shows a local notification and checks budget alerts.
  Future<String> addExpense(String userId, Expense expense) async {
    try {
      final ref = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .add(expense.toFirestore());

      // Notify the user that the expense was logged
      await _notificationService.showExpenseLoggedNotification(
        title: expense.title,
        amount: expense.amount,
        currency: expense.currency,
      );

      // Check if budget alerts should fire
      await checkBudgetAlert(userId);

      return ref.id;
    } catch (e) {
      throw Exception('Failed to add expense: ${e.toString()}');
    }
  }

  /// Updates an existing expense document in Firestore.
  Future<void> updateExpense(String userId, Expense expense) async {
    try {
      await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .doc(expense.id)
          .update(expense.toFirestore());
    } catch (e) {
      throw Exception('Failed to update expense: ${e.toString()}');
    }
  }

  /// Deletes an expense document by [expenseId] for [userId].
  Future<void> deleteExpense(String userId, String expenseId) async {
    try {
      await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .doc(expenseId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete expense: ${e.toString()}');
    }
  }

  // ── Receipt Photo Upload ──────────────────────────────────────────────────

  /// Uploads [imageFile] to Firebase Storage and returns the download URL.
  Future<String> uploadReceiptPhoto(String userId, File imageFile) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref('receipts/$userId/$timestamp.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload receipt: ${e.toString()}');
    }
  }

  // ── Aggregation Helpers ───────────────────────────────────────────────────

  /// Returns the total amount spent in the current calendar month.
  Future<double> getMonthlyTotal(String userId) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      final snapshot = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('date',
              isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
          .get();

      double sum = 0.0;
      for (final d in snapshot.docs) {
        final amount = d.data()['amount'];
        if (amount is num) {
          sum += amount.toDouble();
        }
      }
      return sum;
    } catch (e) {
      throw Exception('Failed to compute monthly total: ${e.toString()}');
    }
  }

  /// Returns total spent in the current week (Mon–Sun).
  Future<double> getWeeklyTotal(String userId) async {
    try {
      final now = DateTime.now();
      final startOfWeek =
          DateTime(now.year, now.month, now.day - (now.weekday - 1));

      final snapshot = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfWeek))
          .get();

      double sum = 0.0;
      for (final d in snapshot.docs) {
        final amount = d.data()['amount'];
        if (amount is num) {
          sum += amount.toDouble();
        }
      }
      return sum;
    } catch (e) {
      throw Exception('Failed to compute weekly total: ${e.toString()}');
    }
  }

  /// Returns the total amount grouped by category for the given [month].
  Future<Map<String, double>> getCategoryTotals(
      String userId, DateTime month) async {
    try {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth =
          DateTime(month.year, month.month + 1, 0, 23, 59, 59);

      final snapshot = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('date',
              isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
          .get();

      final totals = <String, double>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final category = data['categoryId'] as String? ?? 'other';
        final amount = (data['amount'] as num).toDouble();
        totals[category] = (totals[category] ?? 0) + amount;
      }
      return totals;
    } catch (e) {
      throw Exception('Failed to compute category totals: ${e.toString()}');
    }
  }

  /// Returns daily totals for each day in [month] as a map of day → amount.
  Future<Map<int, double>> getDailyTotals(
      String userId, DateTime month) async {
    try {
      final startOfMonth = DateTime(month.year, month.month, 1);
      final endOfMonth =
          DateTime(month.year, month.month + 1, 0, 23, 59, 59);

      final snapshot = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.expensesCollection)
          .where('date',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
          .where('date',
              isLessThanOrEqualTo: Timestamp.fromDate(endOfMonth))
          .get();

      final totals = <int, double>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final date = (data['date'] as Timestamp).toDate();
        final amount = (data['amount'] as num).toDouble();
        totals[date.day] = (totals[date.day] ?? 0) + amount;
      }
      return totals;
    } catch (e) {
      throw Exception('Failed to compute daily totals: ${e.toString()}');
    }
  }

  // ── Budget Alert ──────────────────────────────────────────────────────────

  /// Checks if the user has hit the 80% or 100% budget threshold
  /// and fires a local notification if so.
  Future<void> checkBudgetAlert(String userId) async {
    try {
      // Load user profile to get the budget
      final profileDoc = await _db
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();
      if (!profileDoc.exists) return;

      final profile = UserProfile.fromFirestore(profileDoc);
      if (profile.monthlyBudget <= 0) return; // No budget set

      final total = await getMonthlyTotal(userId);
      final ratio = total / profile.monthlyBudget;

      if (ratio >= AppConstants.budgetExceededThreshold) {
        // 100% — budget exceeded
        await _notificationService.showBudgetExceededNotification();
      } else if (ratio >= AppConstants.budgetWarnThreshold) {
        // 80% — budget warning
        await _notificationService.showBudgetWarningNotification(
          percentage: (ratio * 100).toStringAsFixed(0),
        );
      }
    } catch (e) {
      // Budget checks are non-critical; fail silently
    }
  }
}
