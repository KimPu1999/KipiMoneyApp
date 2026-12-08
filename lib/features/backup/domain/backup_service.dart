import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../../core/database/local_database.dart';

class BackupSnapshot {
  const BackupSnapshot({required this.id, required this.createdAt, required this.scope, required this.payload, required this.digest, required this.recordCount, required this.attachmentCount});
  final String id, scope, payload, digest;
  final DateTime createdAt;
  final int recordCount, attachmentCount;
}

class BackupVerification { const BackupVerification({required this.valid, required this.message, required this.recordCount, required this.digest}); final bool valid; final String message; final int recordCount; final String digest; }

class BackupHistoryItem { const BackupHistoryItem({required this.id, required this.createdAt, required this.scope, required this.recordCount, required this.digest, required this.verificationStatus, required this.storageStatus}); final String id, scope, digest, verificationStatus, storageStatus; final DateTime createdAt; final int recordCount; }

class BackupService {
  const BackupService(this.database);
  final LocalDatabase database;
  static const schemaVersion = 7;
  static const magic = 'KIPI-MONEY-BACKUP';
  static const formatVersion = 1;
  static const _tables = ['profiles', 'accounts', 'categories', 'transactions', 'app_settings', 'saving_goals', 'saving_goal_events', 'recurring_plans', 'recurring_occurrences', 'custom_financial_events'];

  Future<BackupSnapshot> createLogicalSnapshot({String scope = 'full-financial'}) async {
    final db = await database.database;
    return db.transaction((txn) async {
      final profiles = await txn.query('profiles', limit: 1);
      if (profiles.isEmpty) throw StateError('Profile unavailable');
      final data = <String, dynamic>{}; var count = 0;
      for (final table in _tables) { final rows = await txn.query(table); data[table] = rows; count += rows.length; }
      final canonical = jsonEncode(data);
      final digest = sha256.convert(utf8.encode(canonical)).toString();
      final created = DateTime.now(); final id = created.microsecondsSinceEpoch.toString();
      final envelope = jsonEncode({'magic': magic, 'formatVersion': formatVersion, 'schemaVersion': schemaVersion, 'createdAt': created.toUtc().toIso8601String(), 'scope': scope, 'digest': digest, 'recordCount': count, 'attachmentCount': 0, 'data': data});
      final backup = BackupSnapshot(id: id, createdAt: created, scope: scope, payload: envelope, digest: digest, recordCount: count, attachmentCount: 0);
      await txn.insert('backup_history', {'id': id, 'profile_id': profiles.first['id'], 'created_at': created.millisecondsSinceEpoch, 'format_version': formatVersion, 'scope': scope, 'record_count': count, 'attachment_count': 0, 'digest': digest, 'verification_status': 'verified', 'storage_status': 'generated'});
      return backup;
    });
  }

  BackupVerification verify(String payload) {
    try {
      final envelope = jsonDecode(payload);
      if (envelope is! Map || envelope['magic'] != magic || envelope['formatVersion'] != formatVersion || envelope['schemaVersion'] != schemaVersion || envelope['data'] is! Map) return const BackupVerification(valid: false, message: 'Unsupported backup format', recordCount: 0, digest: '');
      final data = envelope['data'] as Map;
      if (!_tables.every(data.containsKey)) return const BackupVerification(valid: false, message: 'Backup manifest is incomplete', recordCount: 0, digest: '');
      final digest = sha256.convert(utf8.encode(jsonEncode(data))).toString();
      final expected = envelope['digest'] as String?;
      if (expected == null || expected != digest) return BackupVerification(valid: false, message: 'Backup integrity check failed', recordCount: 0, digest: digest);
      final count = data.values.whereType<List>().fold<int>(0, (total, rows) => total + rows.length);
      return BackupVerification(valid: true, message: 'Backup format and digest verified', recordCount: count, digest: digest);
    } catch (_) { return const BackupVerification(valid: false, message: 'Backup could not be parsed', recordCount: 0, digest: ''); }
  }

  Future<List<BackupHistoryItem>> history() async {
    final db = await database.database; final profiles = await db.query('profiles', limit: 1); if (profiles.isEmpty) return [];
    final rows = await db.query('backup_history', where: 'profile_id=?', whereArgs: [profiles.first['id']], orderBy: 'created_at DESC');
    return rows.map((row) => BackupHistoryItem(id: row['id'] as String, createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int), scope: row['scope'] as String, recordCount: row['record_count'] as int, digest: row['digest'] as String, verificationStatus: row['verification_status'] as String, storageStatus: row['storage_status'] as String)).toList();
  }
}
