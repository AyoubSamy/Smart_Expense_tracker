import 'package:cloud_firestore/cloud_firestore.dart';

/// Data model representing a single expense entry.
/// Maps directly to the Firestore document schema.
class Expense {
  /// Firestore document ID
  final String id;

  /// UID of the user who owns this expense
  final String userId;

  /// Amount spent (must be > 0)
  final double amount;

  /// Currency code (e.g. 'MAD', 'EUR', 'USD')
  final String currency;

  /// Category ID — must match a document in the 'categories' collection
  final String categoryId;

  /// Short title describing the expense
  final String title;

  /// Optional additional note
  final String? note;

  /// Date the expense occurred
  final DateTime date;

  /// Timestamp when the record was created in Firestore
  final DateTime createdAt;

  /// Whether this is a recurring monthly expense (e.g. rent)
  final bool isRecurring;

  /// Firebase Storage URL for an attached receipt photo (optional)
  final String? receiptUrl;

  const Expense({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currency,
    required this.categoryId,
    required this.title,
    this.note,
    required this.date,
    required this.createdAt,
    this.isRecurring = false,
    this.receiptUrl,
  });

  /// Creates an [Expense] from a Firestore document snapshot.
  factory Expense.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Expense(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      amount: (data['amount'] as num).toDouble(),
      currency: data['currency'] as String? ?? 'MAD',
      categoryId: data['categoryId'] as String? ?? 'other',
      title: data['title'] as String? ?? '',
      note: data['note'] as String?,
      date: (data['date'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isRecurring: data['isRecurring'] as bool? ?? false,
      receiptUrl: data['receiptUrl'] as String?,
    );
  }

  /// Converts this [Expense] to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'amount': amount,
      'currency': currency,
      'categoryId': categoryId,
      'title': title,
      'note': note,
      'date': Timestamp.fromDate(date),
      'createdAt': Timestamp.fromDate(createdAt),
      'isRecurring': isRecurring,
      'receiptUrl': receiptUrl,
    };
  }

  /// Returns a copy of this expense with the given fields replaced.
  Expense copyWith({
    String? id,
    String? userId,
    double? amount,
    String? currency,
    String? categoryId,
    String? title,
    String? note,
    DateTime? date,
    DateTime? createdAt,
    bool? isRecurring,
    String? receiptUrl,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      note: note ?? this.note,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      isRecurring: isRecurring ?? this.isRecurring,
      receiptUrl: receiptUrl ?? this.receiptUrl,
    );
  }

  @override
  String toString() =>
      'Expense(id: $id, title: $title, amount: $amount $currency, date: $date)';
}
