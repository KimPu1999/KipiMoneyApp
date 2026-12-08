import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/ai/domain/financial_insight.dart';
import 'package:kipi_money/features/ai/domain/forecasting_service.dart';
import 'package:kipi_money/features/ai/domain/offline_insight_engine.dart';

void main() {
  test('offline insights preserve accounting semantics and evidence', () {
    final snapshot = FinancialDataSnapshot(id: 's1', currency: 'MMK', start: DateTime(2026, 1), end: DateTime(2026, 2), calculatedAt: DateTime(2026, 2, 1), sourceRevision: 'local-4', incomeMinor: 100000, expenseMinor: 90000, refundMinor: 5000, transactionCount: 4, previousExpenseMinor: 50000, budgetLimitMinor: 100000, savingsCurrentMinor: 20000, savingsTargetMinor: 50000);
    final insights = const OfflineInsightEngine().generate(snapshot);
    expect(insights.map((item) => item.id), containsAll(['positive_cash_flow', 'spending_increased', 'budget_approaching', 'saving_progress']));
    expect(insights.every((item) => item.sourceRevision == 'local-4' && item.evidence.isNotEmpty), isTrue);
  });

  test('forecast reports insufficient history without inventing a value', () {
    const forecast = ForecastingService().monthlyExpenseAverage(currency: 'MMK', completedMonthlyExpenses: []);
    expect(forecast.periodsUsed, 0);
    expect(forecast.method, 'unavailable');
  });
}
