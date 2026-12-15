import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _inrDecimalFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// Formats a [Decimal] monetary amount in Indian Rupee format (e.g., ₹1,25,000).
  static String format(Decimal amount, {bool showDecimals = false}) {
    final doubleValue = amount.toDouble();
    return showDecimals
        ? _inrDecimalFormat.format(doubleValue)
        : _inrFormat.format(doubleValue);
  }
}
