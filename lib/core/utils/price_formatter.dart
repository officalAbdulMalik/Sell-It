import 'package:intl/intl.dart';

/// Formats a numeric price with proper comma placement.
///
/// Examples:
///   formatPrice(1000)      → 'Rs 1,000'
///   formatPrice(75000)     → 'Rs 75,000'
///   formatPrice(1500000)   → 'Rs 1,500,000'
///   formatPrice(0)         → 'Rs 0'
String formatPrice(num? value, {String prefix = 'Rs '}) {
  if (value == null || value == 0) return '${prefix}0';
  final formatter = NumberFormat('#,##0', 'en_US');
  return '$prefix${formatter.format(value)}';
}

/// Same as [formatPrice] but returns only the number string (no prefix).
/// Useful when the currency symbol is rendered separately in the UI.
String formatPriceNumber(num? value) {
  if (value == null || value == 0) return '0';
  final formatter = NumberFormat('#,##0', 'en_US');
  return formatter.format(value);
}
