import '../../../core/database/local_database.dart';

enum ReportPeriod { thisMonth, lastMonth, thisYear, allTime }

class ReportCategoryRow { const ReportCategoryRow(this.name, this.amountMinor, this.count); final String name; final int amountMinor, count; }

class FinancialReport {
  const FinancialReport({required this.currency, required this.period, required this.start, required this.end, required this.incomeMinor, required this.expenseMinor, required this.refundMinor, required this.balanceMinor, required this.assetMinor, required this.liabilityMinor, required this.transactionCount, required this.categories});
  final String currency;
  final ReportPeriod period;
  final DateTime start, end;
  final int incomeMinor, expenseMinor, refundMinor, balanceMinor, assetMinor, liabilityMinor, transactionCount;
  final List<ReportCategoryRow> categories;
  int get netCashFlowMinor => incomeMinor + refundMinor - expenseMinor;
}

class FinancialReportService {
  const FinancialReportService(this.database);
  final LocalDatabase database;

  Future<List<String>> currencies() async {
    final db = await database.database;
    final rows = await db.rawQuery('SELECT DISTINCT currency_code FROM accounts ORDER BY currency_code');
    return rows.map((r) => r['currency_code'] as String).toList();
  }

  Future<FinancialReport> load({String currency = 'MMK', ReportPeriod period = ReportPeriod.thisMonth}) async {
    final db = await database.database;
    final profiles = await db.query('profiles', limit: 1);
    final profileId = profiles.isEmpty ? '' : profiles.first['id'] as String;
    final range = _range(DateTime.now(), period);
    final rows = await db.rawQuery('SELECT t.*, c.name AS category_name FROM transactions t LEFT JOIN categories c ON c.id=t.category_id WHERE t.profile_id=? AND t.currency_code=? AND t.deleted_at IS NULL AND t.occurred_at>=? AND t.occurred_at<? ORDER BY t.occurred_at ASC', [profileId, currency, range.$1.millisecondsSinceEpoch, range.$2.millisecondsSinceEpoch]);
    var income = 0, expenses = 0, refunds = 0;
    final categoryMap = <String, ReportCategoryRow>{};
    for (final row in rows) {
      final amount = row['amount_minor'] as int;
      final type = row['type'] as String;
      if (type == 'income') income += amount;
      if (type == 'expense') { expenses += amount; final name = (row['category_name'] as String?) ?? 'Uncategorized'; final old = categoryMap[name]; categoryMap[name] = ReportCategoryRow(name, (old?.amountMinor ?? 0) + amount, (old?.count ?? 0) + 1); }
      if (type == 'expense_refund') refunds += amount;
    }
    final accounts = await db.query('accounts', where: 'profile_id=? AND currency_code=?', whereArgs: [profileId, currency]);
    var balance = 0, assets = 0, liabilities = 0;
    final allTransactions = await db.query('transactions', where: 'profile_id=? AND currency_code=? AND deleted_at IS NULL', whereArgs: [profileId, currency]);
    for (final account in accounts) {
      var value = account['opening_balance_minor'] as int;
      for (final row in allTransactions.where((t) => t['account_id'] == account['id'])) { if (row['type'] == 'income' || row['type'] == 'expense_refund') value += row['amount_minor'] as int; if (row['type'] == 'expense') value -= row['amount_minor'] as int; }
      final liability = account['type'] == 'credit_card' || account['type'] == 'other_liability';
      balance += liability ? -value : value;
      if (liability) liabilities += value.abs(); else assets += value;
    }
    final categories = categoryMap.values.toList()..sort((a, b) => b.amountMinor.compareTo(a.amountMinor));
    return FinancialReport(currency: currency, period: period, start: range.$1, end: range.$2, incomeMinor: income, expenseMinor: expenses, refundMinor: refunds, balanceMinor: balance, assetMinor: assets, liabilityMinor: liabilities, transactionCount: rows.length, categories: categories);
  }

  String csv(FinancialReport report) {
    final escape = (String value) => '"${value.replaceAll('"', '""')}"';
    final lines = <String>['Metric,Amount minor,Currency', 'Income,${report.incomeMinor},${report.currency}', 'Expenses,${report.expenseMinor},${report.currency}', 'Refunds,${report.refundMinor},${report.currency}', 'Net cash flow,${report.netCashFlowMinor},${report.currency}', 'Current balance,${report.balanceMinor},${report.currency}', 'Assets,${report.assetMinor},${report.currency}', 'Liabilities,${report.liabilityMinor},${report.currency}', '', 'Category,Amount minor,Count'];
    lines.addAll(report.categories.map((row) => '${escape(row.name)},${row.amountMinor},${row.count}'));
    return lines.join('\n');
  }

  (DateTime, DateTime) _range(DateTime now, ReportPeriod period) {
    switch (period) { case ReportPeriod.thisMonth: return (DateTime(now.year, now.month), DateTime(now.year, now.month + 1)); case ReportPeriod.lastMonth: return (DateTime(now.year, now.month - 1), DateTime(now.year, now.month)); case ReportPeriod.thisYear: return (DateTime(now.year), DateTime(now.year + 1)); case ReportPeriod.allTime: return (DateTime(1970), DateTime(now.year, now.month, now.day + 1)); }
  }
}
