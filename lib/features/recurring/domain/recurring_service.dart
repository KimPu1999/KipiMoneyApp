import 'package:sqflite/sqflite.dart';
import '../../../core/database/local_database.dart';
import '../../../core/utils/money.dart';

class RecurringPlan {
  const RecurringPlan({required this.id, required this.name, required this.type, required this.amountMinor, required this.currency, required this.accountId, required this.frequency, required this.interval, required this.nextDue, required this.status});
  final String id, name, type, currency, accountId, frequency, status;
  final int amountMinor, interval;
  final DateTime nextDue;
}

class RecurringOccurrence {
  const RecurringOccurrence({required this.id, required this.planId, required this.scheduledDate, required this.amountMinor, required this.status, required this.planName, required this.currency});
  final String id, planId, status, planName, currency;
  final DateTime scheduledDate;
  final int amountMinor;
}

class RecurringService {
  const RecurringService(this.database);
  final LocalDatabase database;

  Future<List<RecurringPlan>> plans() async {
    final db = await database.database;
    final p = await db.query('profiles', limit: 1);
    if (p.isEmpty) return [];
    final rows = await db.query('recurring_plans', where: 'profile_id=? AND status!=?', whereArgs: [p.first['id'], 'archived'], orderBy: 'status ASC, next_due_date ASC');
    return rows.map((r) => RecurringPlan(id: r['id'] as String, name: r['name'] as String, type: r['plan_type'] as String, amountMinor: r['amount_minor'] as int, currency: r['currency_code'] as String, accountId: r['account_id'] as String, frequency: r['frequency'] as String, interval: r['interval_count'] as int, nextDue: DateTime.fromMillisecondsSinceEpoch(r['next_due_date'] as int), status: r['status'] as String)).toList();
  }

  Future<List<RecurringOccurrence>> upcoming({int days = 45}) async {
    final db = await database.database;
    final until = DateTime.now().add(Duration(days: days)).millisecondsSinceEpoch;
    final rows = await db.rawQuery('SELECT o.id,o.plan_id,o.scheduled_date,o.expected_amount_minor,o.status,p.name,p.currency_code FROM recurring_occurrences o JOIN recurring_plans p ON p.id=o.plan_id WHERE o.scheduled_date<=? AND o.status IN (?,?) ORDER BY o.scheduled_date ASC', [until, 'upcoming', 'due']);
    return rows.map((r) => RecurringOccurrence(id: r['id'] as String, planId: r['plan_id'] as String, scheduledDate: DateTime.fromMillisecondsSinceEpoch(r['scheduled_date'] as int), amountMinor: r['expected_amount_minor'] as int, status: r['status'] as String, planName: r['name'] as String, currency: r['currency_code'] as String)).toList();
  }

  Future<void> create({required String name, required String type, required String amountText, required String accountId, required String frequency, int interval = 1, DateTime? startDate}) async {
    if (name.trim().length < 2) throw const FormatException('Plan name is required');
    if (interval < 1) throw const FormatException('Interval must be positive');
    final db = await database.database;
    final profiles = await db.query('profiles', limit: 1);
    if (profiles.isEmpty) throw StateError('Profile unavailable');
    final accounts = await db.query('accounts', where: 'id=? AND profile_id=? AND is_archived=0', whereArgs: [accountId, profiles.first['id']], limit: 1);
    if (accounts.isEmpty) throw StateError('Account unavailable');
    final currency = accounts.first['currency_code'] as String;
    final amount = Money.parse(amountText, currency);
    final start = _dateOnly(startDate ?? DateTime.now());
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction((txn) async {
      await txn.insert('recurring_plans', {'id': id, 'profile_id': profiles.first['id'], 'name': name.trim(), 'plan_type': type, 'amount_minor': amount, 'currency_code': currency, 'account_id': accountId, 'frequency': frequency, 'interval_count': interval, 'anchor_day': start.day, 'start_date': start.millisecondsSinceEpoch, 'end_date': null, 'next_due_date': start.millisecondsSinceEpoch, 'status': 'active', 'created_at': now, 'updated_at': now});
      await _generate(txn, id, start, DateTime.now().add(const Duration(days: 45)));
    });
  }

  Future<int> generateDue({int days = 45}) async {
    final db = await database.database;
    final rows = await db.query('recurring_plans', where: 'status=?', whereArgs: ['active']);
    var created = 0;
    final until = DateTime.now().add(Duration(days: days));
    await db.transaction((txn) async { for (final row in rows) { created += await _generate(txn, row['id'] as String, DateTime.fromMillisecondsSinceEpoch(row['next_due_date'] as int), until); } });
    return created;
  }

  Future<int> _generate(dynamic txn, String planId, DateTime from, DateTime until) async {
    final planRows = await txn.query('recurring_plans', where: 'id=?', whereArgs: [planId], limit: 1);
    if (planRows.isEmpty) return 0;
    final plan = planRows.first;
    var date = _dateOnly(from);
    var created = 0;
    var guard = 0;
    while (!date.isAfter(until) && guard++ < 120) {
      final inserted = await txn.insert('recurring_occurrences', {'id': '${planId}_${date.millisecondsSinceEpoch}', 'plan_id': planId, 'scheduled_date': date.millisecondsSinceEpoch, 'expected_amount_minor': plan['amount_minor'], 'status': date.isBefore(_dateOnly(DateTime.now())) ? 'due' : 'upcoming', 'transaction_id': null, 'confirmed_at': null, 'created_at': DateTime.now().millisecondsSinceEpoch, 'updated_at': DateTime.now().millisecondsSinceEpoch}, conflictAlgorithm: ConflictAlgorithm.ignore);
      if (inserted > 0) created++;
      date = nextDate(date, plan['frequency'] as String, plan['interval_count'] as int, plan['anchor_day'] as int);
    }
    await txn.update('recurring_plans', {'next_due_date': date.millisecondsSinceEpoch, 'updated_at': DateTime.now().millisecondsSinceEpoch}, where: 'id=?', whereArgs: [planId]);
    return created;
  }

  DateTime nextDate(DateTime current, String frequency, int interval, int anchorDay) {
    if (frequency == 'daily') return current.add(Duration(days: interval));
    if (frequency == 'weekly') return current.add(Duration(days: 7 * interval));
    if (frequency == 'monthly') { final next = DateTime(current.year, current.month + interval, 1); final day = anchorDay > DateTime(next.year, next.month + 1, 0).day ? DateTime(next.year, next.month + 1, 0).day : anchorDay; return DateTime(next.year, next.month, day); }
    if (frequency == 'yearly') { final year = current.year + interval; final day = anchorDay > DateTime(year, current.month + 1, 0).day ? DateTime(year, current.month + 1, 0).day : anchorDay; return DateTime(year, current.month, day); }
    throw const FormatException('Unsupported recurrence frequency');
  }

  Future<void> confirm(String occurrenceId) async {
    final db = await database.database;
    await db.transaction((txn) async {
      final rows = await txn.rawQuery('SELECT o.*,p.profile_id,p.name,p.plan_type,p.account_id,p.currency_code FROM recurring_occurrences o JOIN recurring_plans p ON p.id=o.plan_id WHERE o.id=?', [occurrenceId]);
      if (rows.isEmpty) throw StateError('Occurrence unavailable');
      final row = rows.first;
      if (row['status'] == 'confirmed') return;
      final accounts = await txn.query('accounts', where: 'id=? AND profile_id=? AND is_archived=0', whereArgs: [row['account_id'], row['profile_id']], limit: 1);
      if (accounts.isEmpty || accounts.first['currency_code'] != row['currency_code']) throw StateError('Linked account unavailable');
      final txId = DateTime.now().microsecondsSinceEpoch.toString();
      final now = DateTime.now().millisecondsSinceEpoch;
      final type = row['plan_type'] == 'income' || row['plan_type'] == 'salary' ? 'income' : 'expense';
      await txn.insert('transactions', {'id': txId, 'profile_id': row['profile_id'], 'account_id': row['account_id'], 'destination_account_id': null, 'category_id': null, 'type': type, 'amount_minor': row['expected_amount_minor'], 'currency_code': row['currency_code'], 'note': row['name'], 'occurred_at': row['scheduled_date'], 'created_at': now, 'updated_at': now, 'deleted_at': null});
      await txn.update('recurring_occurrences', {'status': 'confirmed', 'transaction_id': txId, 'confirmed_at': now, 'updated_at': now}, where: 'id=?', whereArgs: [occurrenceId]);
    });
  }

  DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);
}
