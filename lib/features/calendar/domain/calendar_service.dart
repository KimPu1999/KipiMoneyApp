import 'package:sqflite/sqflite.dart';
import '../../../core/database/local_database.dart';
import '../../../core/utils/money.dart';

enum FinancialEventKind { income, expense, refund, recurring, savingsGoal, custom }
enum FinancialEventStatus { actual, expected, planning }

class FinancialCalendarEvent {
  const FinancialCalendarEvent({required this.id, required this.title, required this.date, required this.kind, required this.status, required this.currency, required this.amountMinor, this.sourceId});
  final String id, title, currency;
  final DateTime date;
  final FinancialEventKind kind;
  final FinancialEventStatus status;
  final int? amountMinor;
  final String? sourceId;
}

class CalendarSummary {
  const CalendarSummary({required this.events, required this.incomeMinor, required this.expenseMinor, required this.refundMinor});
  final List<FinancialCalendarEvent> events;
  final int incomeMinor, expenseMinor, refundMinor;
  int get netExpenseMinor => expenseMinor - refundMinor;
}

class CalendarService {
  const CalendarService(this.database);
  final LocalDatabase database;

  Future<CalendarSummary> month(DateTime month, {String? currency}) async {
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return _range(start, end, currency: currency);
  }

  Future<CalendarSummary> day(DateTime day, {String? currency}) async {
    final start = DateTime(day.year, day.month, day.day);
    return _range(start, start.add(const Duration(days: 1)), currency: currency);
  }

  Future<CalendarSummary> _range(DateTime start, DateTime end, {String? currency}) async {
    final db = await database.database;
    final profiles = await db.query('profiles', limit: 1);
    if (profiles.isEmpty) return const CalendarSummary(events: [], incomeMinor: 0, expenseMinor: 0, refundMinor: 0);
    final profileId = profiles.first['id'];
    final events = <FinancialCalendarEvent>[];
    var income = 0, expenses = 0, refunds = 0;
    final rows = await db.rawQuery('SELECT t.id,t.type,t.amount_minor,t.currency_code,t.occurred_at,t.note,c.name AS category_name FROM transactions t LEFT JOIN categories c ON c.id=t.category_id WHERE t.profile_id=? AND t.deleted_at IS NULL AND t.occurred_at>=? AND t.occurred_at<? ${currency == null ? '' : 'AND t.currency_code=?'} ORDER BY t.occurred_at ASC,t.created_at ASC', [profileId, start.millisecondsSinceEpoch, end.millisecondsSinceEpoch, if (currency != null) currency]);
    for (final row in rows) {
      final type = row['type'] as String;
      final amount = row['amount_minor'] as int;
      if (type == 'income') income += amount;
      if (type == 'expense') expenses += amount;
      if (type == 'expense_refund') refunds += amount;
      final kind = type == 'income' ? FinancialEventKind.income : type == 'expense_refund' ? FinancialEventKind.refund : FinancialEventKind.expense;
      events.add(FinancialCalendarEvent(id: 'transaction:${row['id']}', sourceId: row['id'] as String, title: (row['note'] as String?) ?? type, date: DateTime.fromMillisecondsSinceEpoch(row['occurred_at'] as int), kind: kind, status: FinancialEventStatus.actual, currency: row['currency_code'] as String, amountMinor: amount));
    }
    final occurrences = await db.rawQuery('SELECT o.id,o.scheduled_date,o.expected_amount_minor,o.status,p.name,p.currency_code FROM recurring_occurrences o JOIN recurring_plans p ON p.id=o.plan_id WHERE o.scheduled_date>=? AND o.scheduled_date<? AND o.status!=? ${currency == null ? '' : 'AND p.currency_code=?'} ORDER BY o.scheduled_date ASC', [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch, 'confirmed', if (currency != null) currency]);
    for (final row in occurrences) events.add(FinancialCalendarEvent(id: 'occurrence:${row['id']}', sourceId: row['id'] as String, title: row['name'] as String, date: DateTime.fromMillisecondsSinceEpoch(row['scheduled_date'] as int), kind: FinancialEventKind.recurring, status: FinancialEventStatus.expected, currency: row['currency_code'] as String, amountMinor: row['expected_amount_minor'] as int));
    final goals = await db.query('saving_goals', where: 'profile_id=? AND archived_at IS NULL AND target_date>=? AND target_date<? ${currency == null ? '' : 'AND currency_code=?'}', whereArgs: [profileId, start.millisecondsSinceEpoch, end.millisecondsSinceEpoch, if (currency != null) currency]);
    for (final row in goals) events.add(FinancialCalendarEvent(id: 'goal:${row['id']}', sourceId: row['id'] as String, title: '${row['name']} target date', date: DateTime.fromMillisecondsSinceEpoch(row['target_date'] as int), kind: FinancialEventKind.savingsGoal, status: FinancialEventStatus.planning, currency: row['currency_code'] as String, amountMinor: row['target_amount_minor'] as int));
    final custom = await db.query('custom_financial_events', where: 'profile_id=? AND status=? AND event_date>=? AND event_date<? ${currency == null ? '' : 'AND currency_code=?'}', whereArgs: [profileId, 'active', start.millisecondsSinceEpoch, end.millisecondsSinceEpoch, if (currency != null) currency]);
    for (final row in custom) events.add(FinancialCalendarEvent(id: 'custom:${row['id']}', sourceId: row['id'] as String, title: row['title'] as String, date: DateTime.fromMillisecondsSinceEpoch(row['event_date'] as int), kind: FinancialEventKind.custom, status: FinancialEventStatus.planning, currency: (row['currency_code'] as String?) ?? currency ?? 'MMK', amountMinor: row['expected_amount_minor'] as int?));
    events.sort((a, b) => a.date.compareTo(b.date));
    return CalendarSummary(events: events, incomeMinor: income, expenseMinor: expenses, refundMinor: refunds);
  }

  Future<List<String>> currencies() async { final db = await database.database; final rows = await db.rawQuery('SELECT DISTINCT currency_code FROM accounts ORDER BY currency_code'); return rows.map((r) => r['currency_code'] as String).toList(); }

  Future<void> createCustom({required String title, required String type, required DateTime date, String? amountText, String currency = 'MMK', String note = ''}) async {
    if (title.trim().length < 2) throw const FormatException('Event title is required');
    final db = await database.database; final profiles = await db.query('profiles', limit: 1); if (profiles.isEmpty) throw StateError('Profile unavailable');
    final amount = amountText == null || amountText.trim().isEmpty ? null : Money.parse(amountText, currency); final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('custom_financial_events', {'id': DateTime.now().microsecondsSinceEpoch.toString(), 'profile_id': profiles.first['id'], 'title': title.trim(), 'event_type': type, 'event_date': DateTime(date.year, date.month, date.day).millisecondsSinceEpoch, 'expected_amount_minor': amount, 'currency_code': amount == null ? null : currency, 'note': note.trim().isEmpty ? null : note.trim(), 'status': 'active', 'created_at': now, 'updated_at': now});
  }
}
