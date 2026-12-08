import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/core/utils/money.dart';
void main() { test('parses MMK as integer minor units', () { expect(Money.parse('12,500', 'MMK'), 12500); }); test('rejects zero and negative amounts', () { expect(() => Money.parse('0', 'MMK'), throwsFormatException); expect(() => Money.parse('-2', 'MMK'), throwsFormatException); }); test('does not add different currencies', () { expect(() => const Money(1,'MMK') + const Money(1,'USD'), throwsArgumentError); }); }
