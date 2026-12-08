import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/calendar/domain/calendar_service.dart';

void main() {
  test('calendar summary calculates net expense after refunds', () {
    const summary = CalendarSummary(events: [], incomeMinor: 100000, expenseMinor: 80000, refundMinor: 10000);
    expect(summary.netExpenseMinor, 70000);
  });

  test('event identity distinguishes source domains', () {
    const event = FinancialCalendarEvent(id: 'transaction:t1', title: 'Lunch', date: DateTime(2026, 12, 8), kind: FinancialEventKind.expense, status: FinancialEventStatus.actual, currency: 'MMK', amountMinor: 1000, sourceId: 't1');
    expect(event.id, 'transaction:t1');
    expect(event.status, FinancialEventStatus.actual);
  });
}
