import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_expense_tracker/core/theme/app_colors.dart';

/// Predefined expense categories with icons, names, and colors.
/// Documents are stored in the Firestore 'categories' collection.
class Category {
  /// Unique ID matching the Firestore document ID (e.g. 'food', 'transport')
  final String id;

  /// Display name (English)
  final String name;

  /// Emoji icon for this category
  final String icon;

  /// Hex color string (e.g. '#FF6B6B')
  final String colorHex;

  /// True for seeded default categories; false for user-created ones
  final bool isDefault;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.colorHex,
    this.isDefault = true,
  });

  /// Returns the [Color] parsed from [colorHex].
  Color get color => Color(int.parse(colorHex.replaceFirst('#', 'FF'), radix: 16));

  /// Creates a [Category] from a Firestore document snapshot.
  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category(
      id: doc.id,
      name: data['name'] as String? ?? '',
      icon: data['icon'] as String? ?? '📦',
      colorHex: data['color'] as String? ?? '#BDC3C7',
      isDefault: data['isDefault'] as bool? ?? false,
    );
  }

  /// Converts this [Category] to a Firestore-compatible map.
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'icon': icon,
      'color': colorHex,
      'isDefault': isDefault,
    };
  }

  /// The full list of default categories to seed on first login.
  static List<Category> get defaults => [
        const Category(id: 'food', name: 'Food & Drinks', icon: '🍔', colorHex: '#FF6B6B'),
        const Category(id: 'transport', name: 'Transport', icon: '🚗', colorHex: '#4ECDC4'),
        const Category(id: 'housing', name: 'Housing', icon: '🏠', colorHex: '#45B7D1'),
        const Category(id: 'health', name: 'Health', icon: '💊', colorHex: '#96CEB4'),
        const Category(id: 'entertainment', name: 'Entertainment', icon: '🎬', colorHex: '#FFEAA7'),
        const Category(id: 'shopping', name: 'Shopping', icon: '🛍️', colorHex: '#DDA0DD'),
        const Category(id: 'education', name: 'Education', icon: '📚', colorHex: '#98D8C8'),
        const Category(id: 'savings', name: 'Savings', icon: '💰', colorHex: '#F7DC6F'),
        const Category(id: 'other', name: 'Other', icon: '📦', colorHex: '#BDC3C7'),
      ];

  /// Returns the [Color] for a given category ID from the palette.
  static Color colorForId(String id) => AppColors.forCategory(id);

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
