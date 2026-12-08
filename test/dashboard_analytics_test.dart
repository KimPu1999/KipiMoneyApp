import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/dashboard/domain/dashboard_analytics.dart';
import 'package:kipi_money/features/dashboard/domain/smart_insights.dart';

void main() {
  test('smart insights are explainable and use supplied totals', () {
    const snapshot = DashboardSnapshot(balanceByCurrency: {'MMK': 800}, incomeByCurrency: {'MMK': 1000}, expenseByCurrency: {'MMK': 200}, categoryTotals: [CategoryTotal('Food', 'MMK', 200, 2)], recent: [], transactionCount: 2, periodStart: DateTime(2026, 1), periodEnd: DateTime(2026, 2), profileName: '');
    final insights = const SmartInsightEngine().generate(snapshot);
    expect(insights.map((x) => x.id), contains('positive_cash_flow'));
    expect(insights.map((x) => x.id), contains('top_category_Food'));
  });
}
