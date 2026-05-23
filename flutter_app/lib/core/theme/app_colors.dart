/// App-wide color palette for Smart Expense Tracker.
/// Both light and dark themes draw from these constants.
import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // Non-instantiable utility class

  // ── Brand ──────────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF6C63FF);       // Purple — main brand
  static const Color primaryLight = Color(0xFF9D97FF);  // Lighter purple
  static const Color primaryDark = Color(0xFF4A42CC);   // Darker purple

  static const Color accent = Color(0xFF00D4AA);        // Teal — highlight/CTA
  static const Color accentDark = Color(0xFF00A882);

  // ── Background ─────────────────────────────────────────────────────────────
  static const Color backgroundDark = Color(0xFF0F0F1A);   // True dark bg
  static const Color surfaceDark = Color(0xFF1A1A2E);      // Card bg dark
  static const Color surfaceDark2 = Color(0xFF16213E);     // Elevated dark

  static const Color backgroundLight = Color(0xFFF8F7FF);  // Soft off-white
  static const Color surfaceLight = Color(0xFFFFFFFF);     // Card bg light

  // ── Semantic ───────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00C896);     // Green — positive
  static const Color warning = Color(0xFFFFB74D);     // Amber — caution
  static const Color error = Color(0xFFFF5252);       // Red — danger
  static const Color info = Color(0xFF42A5F5);        // Blue — informational

  // ── Category Colors ────────────────────────────────────────────────────────
  static const Color catFood = Color(0xFFFF6B6B);          // Food & Drinks
  static const Color catTransport = Color(0xFF4ECDC4);     // Transport
  static const Color catHousing = Color(0xFF45B7D1);       // Housing
  static const Color catHealth = Color(0xFF96CEB4);        // Health
  static const Color catEntertainment = Color(0xFFFFEAA7); // Entertainment
  static const Color catShopping = Color(0xFFDDA0DD);      // Shopping
  static const Color catEducation = Color(0xFF98D8C8);     // Education
  static const Color catSavings = Color(0xFFF7DC6F);       // Savings
  static const Color catOther = Color(0xFFBDC3C7);         // Other

  // ── Text ───────────────────────────────────────────────────────────────────
  static const Color textPrimaryDark = Color(0xFFEEEEFF);
  static const Color textSecondaryDark = Color(0xFF9090B0);
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6B6B8A);

  // ── Gradient definitions ───────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF9D50BB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradientDark = LinearGradient(
    colors: [surfaceDark, surfaceDark2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Utility ────────────────────────────────────────────────────────────────
  /// Returns the color associated with a given category ID.
  static Color forCategory(String categoryId) {
    switch (categoryId) {
      case 'food':
        return catFood;
      case 'transport':
        return catTransport;
      case 'housing':
        return catHousing;
      case 'health':
        return catHealth;
      case 'entertainment':
        return catEntertainment;
      case 'shopping':
        return catShopping;
      case 'education':
        return catEducation;
      case 'savings':
        return catSavings;
      default:
        return catOther;
    }
  }
}
