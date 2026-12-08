import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/budgets/domain/budget_service.dart';

void main() {
  final budget = BudgetRecord(
    id: 'b1',
    name: 'Monthly living',
    limitMinor: 100000,
    currency: 'MMK',
    start: DateTime(2026, 12),
    end: DateTime(2027, 1),
  );

  test('calculates net spending, remaining, and utilization', () {
    final progress = BudgetProgress(budget: budget, gross: 65000, refunds: 5000);
    expect(progress.net, 60000);
    expect(progress.remaining, 40000);
    expect(progress.overspent, 0);
    expect(progress.utilization, 0.6);
  });

  test('reports overspending after refunds', () {
    final progress = BudgetProgress(budget: budget, gross: 120000, refunds: 10000);
    expect(progress.net, 110000);
    expect(progress.remaining, -10000);
    expect(progress.overspent, 10000);
  });
}
