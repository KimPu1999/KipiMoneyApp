import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/reports/domain/financial_report_service.dart';
import 'package:kipi_money/core/database/local_database.dart';

void main() {
  test('net cash flow includes refunds but not opening balances', () {
    const report = FinancialReport(currency: 'MMK', period: ReportPeriod.thisMonth, start: DateTime(2026, 1), end: DateTime(2026, 2), incomeMinor: 500000, expenseMinor: 220000, refundMinor: 20000, balanceMinor: 900000, assetMinor: 900000, liabilityMinor: 0, transactionCount: 4, categories: []);
    expect(report.netCashFlowMinor, 300000);
  });

  test('CSV escapes category labels', () {
    const service = FinancialReportService(LocalDatabase.instance);
    const report = FinancialReport(currency: 'MMK', period: ReportPeriod.allTime, start: DateTime(1970), end: DateTime(2026), incomeMinor: 0, expenseMinor: 10, refundMinor: 0, balanceMinor: 0, assetMinor: 0, liabilityMinor: 0, transactionCount: 1, categories: [ReportCategoryRow('Food, "home"', 10, 1)]);
    expect(service.csv(report), contains('"Food, ""home""",10,1'));
  });
}
