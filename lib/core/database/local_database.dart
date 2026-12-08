import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class LocalDatabase {
  LocalDatabase._();
  static final instance = LocalDatabase._();
  Database? _db;
  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final db = await openDatabase(join(await getDatabasesPath(), 'kipi_money.sqlite'), version: 7, onConfigure: (d) async => d.execute('PRAGMA foreign_keys = ON'), onCreate: (d, _) async {
      await d.execute('CREATE TABLE profiles(id TEXT PRIMARY KEY, display_name TEXT NOT NULL, default_currency TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)');
      await d.execute('CREATE TABLE accounts(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, name TEXT NOT NULL, type TEXT NOT NULL, currency_code TEXT NOT NULL, opening_balance_minor INTEGER NOT NULL, icon_key TEXT NOT NULL, color_key TEXT NOT NULL, is_archived INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(profile_id) REFERENCES profiles(id))');
      await d.execute('CREATE TABLE categories(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, name TEXT NOT NULL, localization_key TEXT, type TEXT NOT NULL, icon_key TEXT NOT NULL, color_key TEXT NOT NULL, is_system INTEGER NOT NULL DEFAULT 0, is_archived INTEGER NOT NULL DEFAULT 0, FOREIGN KEY(profile_id) REFERENCES profiles(id))');
      await d.execute('CREATE TABLE transactions(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, account_id TEXT NOT NULL, destination_account_id TEXT, category_id TEXT, type TEXT NOT NULL, amount_minor INTEGER NOT NULL CHECK(amount_minor > 0), currency_code TEXT NOT NULL, note TEXT, occurred_at INTEGER NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER, FOREIGN KEY(profile_id) REFERENCES profiles(id), FOREIGN KEY(account_id) REFERENCES accounts(id), FOREIGN KEY(destination_account_id) REFERENCES accounts(id), FOREIGN KEY(category_id) REFERENCES categories(id))');
      await d.execute('CREATE TABLE app_settings(key TEXT PRIMARY KEY, value TEXT NOT NULL, updated_at INTEGER NOT NULL)');
      for (final index in ['account_id','profile_id','category_id','occurred_at','type']) { await d.execute('CREATE INDEX idx_transactions_$index ON transactions($index)'); }
      await _createPerformanceIndexes(d);
      await _seed(d);
      await _createSavingsTables(d);
      await _createRecurringTables(d);
      await _createCalendarTables(d);
      await _createBackupTables(d);
      await _createSyncTables(d);
    }, onUpgrade: (d, oldVersion, _) async { if (oldVersion < 2) await _createSavingsTables(d); if (oldVersion < 3) await _createRecurringTables(d); if (oldVersion < 4) await _createCalendarTables(d); if (oldVersion < 5) await _createBackupTables(d); if (oldVersion < 6) await _createSyncTables(d); if (oldVersion < 7) await _createPerformanceIndexes(d); });
    return db;
  }

  static Future<void> _createSavingsTables(DatabaseExecutor d) async {
    await d.execute('CREATE TABLE saving_goals(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, name TEXT NOT NULL, description TEXT, goal_type TEXT NOT NULL, currency_code TEXT NOT NULL, target_amount_minor INTEGER NOT NULL CHECK(target_amount_minor > 0), target_date INTEGER, priority TEXT NOT NULL, icon_key TEXT NOT NULL, color_key TEXT NOT NULL, status TEXT NOT NULL, completed_at INTEGER, archived_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(profile_id) REFERENCES profiles(id))');
    await d.execute('CREATE TABLE saving_goal_events(id TEXT PRIMARY KEY, operation_id TEXT NOT NULL UNIQUE, profile_id TEXT NOT NULL, goal_id TEXT NOT NULL, account_id TEXT NOT NULL, event_type TEXT NOT NULL, amount_minor INTEGER NOT NULL CHECK(amount_minor > 0), currency_code TEXT NOT NULL, note TEXT, occurred_at INTEGER NOT NULL, deleted_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(profile_id) REFERENCES profiles(id), FOREIGN KEY(goal_id) REFERENCES saving_goals(id), FOREIGN KEY(account_id) REFERENCES accounts(id))');
    await d.execute('CREATE INDEX idx_saving_goals_profile ON saving_goals(profile_id, status)');
    await d.execute('CREATE INDEX idx_saving_events_goal ON saving_goal_events(goal_id, deleted_at, occurred_at)');
    await d.execute('CREATE INDEX idx_saving_events_account ON saving_goal_events(account_id, deleted_at)');
  }

  static Future<void> _createRecurringTables(DatabaseExecutor d) async {
    await d.execute('CREATE TABLE recurring_plans(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, name TEXT NOT NULL, plan_type TEXT NOT NULL, amount_minor INTEGER NOT NULL CHECK(amount_minor > 0), currency_code TEXT NOT NULL, account_id TEXT NOT NULL, frequency TEXT NOT NULL, interval_count INTEGER NOT NULL CHECK(interval_count > 0), anchor_day INTEGER NOT NULL, start_date INTEGER NOT NULL, end_date INTEGER, next_due_date INTEGER NOT NULL, status TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(profile_id) REFERENCES profiles(id), FOREIGN KEY(account_id) REFERENCES accounts(id))');
    await d.execute('CREATE TABLE recurring_occurrences(id TEXT PRIMARY KEY, plan_id TEXT NOT NULL, scheduled_date INTEGER NOT NULL, expected_amount_minor INTEGER NOT NULL CHECK(expected_amount_minor > 0), status TEXT NOT NULL, transaction_id TEXT, confirmed_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, UNIQUE(plan_id, scheduled_date), FOREIGN KEY(plan_id) REFERENCES recurring_plans(id), FOREIGN KEY(transaction_id) REFERENCES transactions(id))');
    await d.execute('CREATE INDEX idx_recurring_plans_profile ON recurring_plans(profile_id, status, next_due_date)');
    await d.execute('CREATE INDEX idx_recurring_occurrences_due ON recurring_occurrences(plan_id, scheduled_date, status)');
  }

  static Future<void> _createCalendarTables(DatabaseExecutor d) async {
    await d.execute('CREATE TABLE custom_financial_events(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, title TEXT NOT NULL, event_type TEXT NOT NULL, event_date INTEGER NOT NULL, expected_amount_minor INTEGER, currency_code TEXT, note TEXT, status TEXT NOT NULL, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, FOREIGN KEY(profile_id) REFERENCES profiles(id))');
    await d.execute('CREATE INDEX idx_custom_financial_events_profile_date ON custom_financial_events(profile_id, event_date, status)');
  }

  static Future<void> _createBackupTables(DatabaseExecutor d) async {
    await d.execute('CREATE TABLE backup_history(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, created_at INTEGER NOT NULL, format_version INTEGER NOT NULL, scope TEXT NOT NULL, record_count INTEGER NOT NULL, attachment_count INTEGER NOT NULL, digest TEXT NOT NULL, verification_status TEXT NOT NULL, storage_status TEXT NOT NULL, FOREIGN KEY(profile_id) REFERENCES profiles(id))');
    await d.execute('CREATE INDEX idx_backup_history_profile_date ON backup_history(profile_id, created_at DESC)');
  }

  static Future<void> _createSyncTables(DatabaseExecutor d) async {
    await d.execute('CREATE TABLE sync_operations(id TEXT PRIMARY KEY, profile_id TEXT NOT NULL, entity_type TEXT NOT NULL, entity_id TEXT NOT NULL, operation_type TEXT NOT NULL, mutation_group_id TEXT NOT NULL, base_server_revision INTEGER NOT NULL DEFAULT 0, local_revision INTEGER NOT NULL DEFAULT 1, payload_version INTEGER NOT NULL DEFAULT 1, payload_json TEXT NOT NULL, status TEXT NOT NULL, retry_count INTEGER NOT NULL DEFAULT 0, last_error TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, acknowledged_at INTEGER, FOREIGN KEY(profile_id) REFERENCES profiles(id))');
    await d.execute('CREATE UNIQUE INDEX idx_sync_operations_profile_id ON sync_operations(profile_id, id)');
    await d.execute('CREATE INDEX idx_sync_operations_queue ON sync_operations(profile_id, status, created_at)');
    await d.execute('CREATE INDEX idx_sync_operations_entity ON sync_operations(profile_id, entity_type, entity_id, status)');
  }

  static Future<void> _createPerformanceIndexes(DatabaseExecutor d) async {
    await d.execute('CREATE INDEX IF NOT EXISTS idx_transactions_profile_currency_date ON transactions(profile_id, currency_code, deleted_at, occurred_at)');
    await d.execute('CREATE INDEX IF NOT EXISTS idx_transactions_profile_account_live ON transactions(profile_id, account_id, deleted_at)');
  }

  Future<void> _seed(Database d) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final profile = const Uuid().v4();
    await d.insert('profiles', {'id': profile, 'display_name': 'Kipi User', 'default_currency': 'MMK', 'created_at': now, 'updated_at': now});
    await d.insert('accounts', {'id': const Uuid().v4(), 'profile_id': profile, 'name': 'Cash', 'type': 'cash', 'currency_code': 'MMK', 'opening_balance_minor': 0, 'icon_key': 'wallet', 'color_key': 'primary', 'is_archived': 0, 'created_at': now, 'updated_at': now});
    final names = ['Salary','Business','Freelance','Bonus','Gift','Other Income','Food and Drinks','Transportation','Shopping','Housing','Utilities','Healthcare','Education','Entertainment','Family','Travel','Other Expenses'];
    for (var i = 0; i < names.length; i++) { await d.insert('categories', {'id': const Uuid().v4(), 'profile_id': profile, 'name': names[i], 'localization_key': names[i].toLowerCase().replaceAll(' ', '_'), 'type': i < 6 ? 'income' : 'expense', 'icon_key': 'category', 'color_key': i < 6 ? 'income' : 'expense', 'is_system': 1, 'is_archived': 0}); }
  }
}
