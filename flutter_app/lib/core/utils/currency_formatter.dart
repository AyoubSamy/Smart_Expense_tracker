import 'package:intl/intl.dart';

/// Utility functions for formatting currency amounts.
class CurrencyFormatter {
  CurrencyFormatter._(); // Non-instantiable utility class

  /// Format [amount] as a currency string for the given [currency] code.
  /// Example: formatAmount(1234.5, 'MAD') → '1,234.50 MAD'
  static String formatAmount(double amount, String currency) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '${formatter.format(amount)} $currency';
  }

  /// Format [amount] as a compact currency string.
  /// Example: formatCompact(1234.5, 'MAD') → '1.2K MAD'
  static String formatCompact(double amount, String currency) {
    final formatter = NumberFormat.compact(locale: 'en_US');
    return '${formatter.format(amount)} $currency';
  }

  /// Return only the number portion, formatted with commas.
  /// Example: formatNumber(1234.5) → '1,234.50'
  static String formatNumber(double amount) {
    return NumberFormat('#,##0.00', 'en_US').format(amount);
  }

  /// Return currency symbol for a given code.
  static String currencySymbol(String code) {
    switch (code) {
      case 'MAD':
        return 'د.م.';
      case 'EUR':
        return '€';
      case 'USD':
        return '\$';
      case 'GBP':
        return '£';
      default:
        return code;
    }
  }
}
