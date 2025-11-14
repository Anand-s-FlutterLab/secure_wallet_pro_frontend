import 'package:intl/intl.dart';

/// Utility class for formatting currency values
/// Uses USD-style formatting (thousands separator every 3 digits)
class CurrencyFormatter {
  /// Get a currency formatter with specified decimal digits
  /// Uses en_US locale to ensure USD-style formatting (100,000,000.00)
  static NumberFormat currency({int decimalDigits = 0}) {
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: '₹',
      decimalDigits: decimalDigits,
    );
  }

  /// Format a currency value with specified decimal digits
  static String format(double value, {int decimalDigits = 0}) {
    return currency(decimalDigits: decimalDigits).format(value);
  }

  /// Format currency for charts (compact format like ₹1.2K, ₹1.5M)
  static String formatCompact(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }
}

