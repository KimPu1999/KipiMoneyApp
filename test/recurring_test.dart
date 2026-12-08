import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/recurring/domain/recurring_service.dart';
import 'package:kipi_money/core/database/local_database.dart';

void main() {
  final service = const RecurringService(LocalDatabase.instance);

  test('monthly recurrence uses the last day for short months', () {
    final next = service.nextDate(DateTime(2026, 1, 31), 'monthly', 1, 31);
    expect(next, DateTime(2026, 2, 28));
  });

  test('weekly recurrence advances by calendar weeks', () {
    final next = service.nextDate(DateTime(2026, 12, 8), 'weekly', 2, 8);
    expect(next, DateTime(2026, 12, 22));
  });
}
