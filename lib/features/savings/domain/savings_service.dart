import '../../../core/database/local_database.dart';
import '../../../core/utils/money.dart';

class SavingGoal {
  const SavingGoal({required this.id, required this.name, required this.type, required this.currency, required this.targetMinor, required this.allocatedMinor, required this.targetDate, required this.status, required this.priority});
  final String id, name, type, currency, status, priority;
  final int targetMinor, allocatedMinor;
  final DateTime? targetDate;
  int get remainingMinor => targetMinor > allocatedMinor ? targetMinor - allocatedMinor : 0;
  double get progress => targetMinor == 0 ? 0 : allocatedMinor / targetMinor;
}

class SavingsSummary {
  const SavingsSummary({required this.goals, required this.totalAllocated, required this.totalTarget, required this.activeCount, required this.completedCount});
  final List<SavingGoal> goals;
  final int totalAllocated, totalTarget, activeCount, completedCount;
}

class SavingsService {
  const SavingsService(this.database);
  final LocalDatabase database;
  static const eligibleTypes = {'cash', 'bank', 'mobile_wallet', 'savings', 'prepaid_card'};

  Future<SavingsSummary> summary({String? currency}) async {
    final goals = await list(currency: currency);
    return SavingsSummary(goals: goals, totalAllocated: goals.fold(0, (v, g) => v + g.allocatedMinor), totalTarget: goals.fold(0, (v, g) => v + g.targetMinor), activeCount: goals.where((g) => g.status == 'active').length, completedCount: goals.where((g) => g.status == 'completed').length);
  }

  Future<List<SavingGoal>> list({String? currency}) async {
    final db = await database.database;
    final p = await db.query('profiles', limit: 1);
    if (p.isEmpty) return [];
    final where = currency == null ? 'profile_id=? AND archived_at IS NULL' : 'profile_id=? AND archived_at IS NULL AND currency_code=?';
    final args = currency == null ? [p.first['id']] : [p.first['id'], currency];
    final rows = await db.query('saving_goals', where: where, whereArgs: args, orderBy: 'status ASC, target_date ASC, name ASC');
    final result = <SavingGoal>[];
    for (final row in rows) result.add(await _mapGoal(db, row));
    return result;
  }

  Future<SavingGoal> get(String id) async {
    final db = await database.database;
    final rows = await db.query('saving_goals', where: 'id=? AND archived_at IS NULL', whereArgs: [id], limit: 1);
    if (rows.isEmpty) throw StateError('Saving goal not found');
    return _mapGoal(db, rows.first);
  }

  Future<SavingGoal> _mapGoal(dynamic db, Map<String, Object?> row) async {
    final events = await db.query('saving_goal_events', where: 'goal_id=? AND deleted_at IS NULL', whereArgs: [row['id']]);
    var allocated = 0;
    for (final event in events) allocated += event['event_type'] == 'allocation' ? event['amount_minor'] as int : -(event['amount_minor'] as int);
    return SavingGoal(id: row['id'] as String, name: row['name'] as String, type: row['goal_type'] as String, currency: row['currency_code'] as String, targetMinor: row['target_amount_minor'] as int, allocatedMinor: allocated, targetDate: row['target_date'] == null ? null : DateTime.fromMillisecondsSinceEpoch(row['target_date'] as int), status: row['status'] as String, priority: row['priority'] as String);
  }

  Future<void> create({required String name, required String type, required String currency, required String targetText, DateTime? targetDate, String priority = 'medium', String? accountId, String? initialAllocationText}) async {
    final target = Money.parse(targetText, currency);
    final initial = initialAllocationText == null || initialAllocationText.trim().isEmpty ? 0 : Money.parse(initialAllocationText, currency);
    if (name.trim().length < 2) throw const FormatException('Goal name is required');
    if (targetDate != null && targetDate.isBefore(DateTime.now().subtract(const Duration(days: 1)))) throw const FormatException('Target date cannot be in the past');
    final db = await database.database;
    await db.transaction((txn) async {
      final profile = await txn.query('profiles', limit: 1);
      if (profile.isEmpty) throw StateError('Profile unavailable');
      if (initial > 0 && accountId == null) throw const FormatException('Choose a wallet for the initial allocation');
      if (initial > 0) await _validateAvailability(txn, accountId!, currency, initial);
      final now = DateTime.now().millisecondsSinceEpoch;
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      await txn.insert('saving_goals', {'id': id, 'profile_id': profile.first['id'], 'name': name.trim(), 'description': null, 'goal_type': type, 'currency_code': currency, 'target_amount_minor': target, 'target_date': targetDate?.millisecondsSinceEpoch, 'priority': priority, 'icon_key': 'flag', 'color_key': 'savings', 'status': 'active', 'completed_at': null, 'archived_at': null, 'created_at': now, 'updated_at': now});
      if (initial > 0) await _insertEvent(txn, profile.first['id'] as String, id, accountId!, 'allocation', initial, currency, 'Initial allocation');
    });
  }

  Future<void> contribute({required String goalId, required String accountId, required String amountText, String note = ''}) async {
    final db = await database.database;
    await db.transaction((txn) async {
      final goal = await _goalRow(txn, goalId);
      final amount = Money.parse(amountText, goal['currency_code'] as String);
      await _validateAvailability(txn, accountId, goal['currency_code'] as String, amount);
      await _insertEvent(txn, goal['profile_id'] as String, goalId, accountId, 'allocation', amount, goal['currency_code'] as String, note);
    });
  }

  Future<void> release({required String goalId, required String accountId, required String amountText, String note = ''}) async {
    final db = await database.database;
    await db.transaction((txn) async {
      final goal = await _goalRow(txn, goalId);
      final amount = Money.parse(amountText, goal['currency_code'] as String);
      final events = await txn.query('saving_goal_events', where: 'goal_id=? AND account_id=? AND deleted_at IS NULL', whereArgs: [goalId, accountId]);
      var available = 0;
      for (final event in events) available += event['event_type'] == 'allocation' ? event['amount_minor'] as int : -(event['amount_minor'] as int);
      if (amount > available) throw const FormatException('Release exceeds this wallet allocation');
      await _insertEvent(txn, goal['profile_id'] as String, goalId, accountId, 'release', amount, goal['currency_code'] as String, note);
    });
  }

  Future<Map<String, Object?>> _goalRow(dynamic txn, String id) async {
    final rows = await txn.query('saving_goals', where: 'id=? AND archived_at IS NULL', whereArgs: [id], limit: 1);
    if (rows.isEmpty) throw StateError('Saving goal not found');
    if (rows.first['status'] != 'active') throw const FormatException('This goal is not accepting allocations');
    return rows.first;
  }

  Future<void> _validateAvailability(dynamic txn, String accountId, String currency, int amount) async {
    final accounts = await txn.query('accounts', where: 'id=? AND is_archived=0', whereArgs: [accountId], limit: 1);
    if (accounts.isEmpty || !eligibleTypes.contains(accounts.first['type'])) throw const FormatException('Choose an eligible active asset wallet');
    if (accounts.first['currency_code'] != currency) throw const FormatException('Wallet currency must match the goal currency');
    final balance = await _balance(txn, accounts.first);
    final reservedRows = await txn.query('saving_goal_events', where: 'account_id=? AND currency_code=? AND deleted_at IS NULL', whereArgs: [accountId, currency]);
    var reserved = 0;
    for (final row in reservedRows) reserved += row['event_type'] == 'allocation' ? row['amount_minor'] as int : -(row['amount_minor'] as int);
    if (amount > balance - reserved) throw const FormatException('Insufficient unallocated wallet funds');
  }

  Future<int> _balance(dynamic txn, Map<String, Object?> account) async {
    var balance = account['opening_balance_minor'] as int;
    final rows = await txn.query('transactions', where: 'account_id=? AND deleted_at IS NULL', whereArgs: [account['id']]);
    for (final row in rows) { if (row['type'] == 'income' || row['type'] == 'expense_refund') balance += row['amount_minor'] as int; if (row['type'] == 'expense') balance -= row['amount_minor'] as int; }
    return balance;
  }

  Future<void> _insertEvent(dynamic txn, String profileId, String goalId, String accountId, String type, int amount, String currency, String note) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final operation = DateTime.now().microsecondsSinceEpoch.toString();
    await txn.insert('saving_goal_events', {'id': operation, 'operation_id': operation, 'profile_id': profileId, 'goal_id': goalId, 'account_id': accountId, 'event_type': type, 'amount_minor': amount, 'currency_code': currency, 'note': note.trim().isEmpty ? null : note.trim(), 'occurred_at': now, 'deleted_at': null, 'created_at': now, 'updated_at': now});
  }
}
