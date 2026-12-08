import 'package:flutter_test/flutter_test.dart';
import 'package:kipi_money/features/backup/domain/backup_service.dart';
import 'package:kipi_money/core/database/local_database.dart';

void main() {
  test('rejects tampered backup payloads', () {
    const service = BackupService(LocalDatabase.instance);
    final result = service.verify('{"magic":"KIPI-MONEY-BACKUP","formatVersion":1,"schemaVersion":7,"digest":"bad","data":{"profiles":[],"accounts":[],"categories":[],"transactions":[],"app_settings":[],"saving_goals":[],"saving_goal_events":[],"recurring_plans":[],"recurring_occurrences":[],"custom_financial_events":[]}}');
    expect(result.valid, isFalse);
    expect(result.message, 'Backup integrity check failed');
  });

  test('rejects unsupported backup versions', () {
    const service = BackupService(LocalDatabase.instance);
    final result = service.verify('{"magic":"KIPI-MONEY-BACKUP","formatVersion":99,"data":{}}');
    expect(result.valid, isFalse);
    expect(result.message, 'Unsupported backup format');
  });
}
