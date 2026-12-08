import 'package:intl/intl.dart';
class Money {
  const Money(this.minorUnits, this.currencyCode);
  final int minorUnits; final String currencyCode;
  static const maxMinorUnits = 9000000000000000;
  Money operator +(Money other) { _same(other); return Money(minorUnits + other.minorUnits, currencyCode); }
  Money operator -(Money other) { _same(other); return Money(minorUnits - other.minorUnits, currencyCode); }
  void _same(Money other) { if (currencyCode != other.currencyCode) throw ArgumentError('Currencies must match'); }
  String format([String? locale]) => NumberFormat.currency(locale: locale, name: currencyCode, decimalDigits: currencyCode == 'MMK' ? 0 : 2).format(minorUnits / (currencyCode == 'MMK' ? 1 : 100));
  static int parse(String raw, String currency) { final cleaned = raw.replaceAll(',', '').trim(); final value = double.tryParse(cleaned); if (value == null || value <= 0) throw const FormatException('Amount must be positive'); final minor = (value * (currency == 'MMK' ? 1 : 100)).round(); if (minor <= 0 || minor > maxMinorUnits) throw const FormatException('Amount is out of range'); return minor; }
}
