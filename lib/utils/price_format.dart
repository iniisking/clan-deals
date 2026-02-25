import 'package:intl/intl.dart';

String formatPrice(double value) {
  return NumberFormat('#,##0.00').format(value);
}

String formatPriceString(String value) {
  final cleaned = value.replaceAll(RegExp(r'[^\d.]'), '').trim();
  final parsed = double.tryParse(cleaned);
  return formatPrice(parsed ?? 0.0);
}
