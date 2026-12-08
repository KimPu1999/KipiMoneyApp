import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/local_database.dart';
import '../domain/sync_models.dart';

class SyncQueueRepository {
  const SyncQueueRepository(this.database);
  final LocalDatabase database;

  Future<String> enqueue({required SyncEntityType entityType, required String entityId, required SyncOperationType operationType, required String payloadJson, String? mutationGroupId, int baseServerRevision = 0, int localRevision = 1, int payloadVersion = 1}) async {
    final db = await database.database;
    final profiles = await db.query('profiles', columns: ['id'], limit: 1);
    if (profiles.isEmpty) throw StateError('Profile unavailable');
    jsonDecode(payloadJson);
    final id = const Uuid().v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('sync_operations', {'id': id, 'profile_id': profiles.first['id'], 'entity_type': entityType.name, 'entity_id': entityId, 'operation_type': operationType.name, 'mutation_group_id': mutationGroupId ?? id, 'base_server_revision': baseServerRevision, 'local_revision': localRevision, 'payload_version': payloadVersion, 'payload_json': payloadJson, 'status': SyncOperationStatus.pending.name, 'retry_count': 0, 'created_at': now, 'updated_at': now});
    return id;
  }

  Future<List<SyncOperation>> pending({int limit = 50}) async {
    final db = await database.database;
    final rows = await db.rawQuery('SELECT * FROM sync_operations WHERE status IN (?, ?) ORDER BY created_at ASC LIMIT ?', [SyncOperationStatus.pending.name, SyncOperationStatus.retryScheduled.name, limit]);
    return rows.map(_map).toList();
  }

  Future<int> count({SyncOperationStatus? status}) async {
    final db = await database.database;
    final where = status == null ? '' : ' WHERE status=?';
    final rows = await db.rawQuery('SELECT COUNT(*) AS count FROM sync_operations$where', status == null ? [] : [status.name]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<void> markRetry(String id, String error) async {
    final db = await database.database;
    await db.rawUpdate('UPDATE sync_operations SET status=?, retry_count=retry_count+1, last_error=?, updated_at=? WHERE id=?', [SyncOperationStatus.retryScheduled.name, error, DateTime.now().millisecondsSinceEpoch, id]);
  }

  SyncOperation _map(Map<String, Object?> r) => SyncOperation(id: r['id'] as String, profileId: r['profile_id'] as String, entityType: SyncEntityType.values.byName(r['entity_type'] as String), entityId: r['entity_id'] as String, operationType: SyncOperationType.values.byName(r['operation_type'] as String), mutationGroupId: r['mutation_group_id'] as String, baseServerRevision: r['base_server_revision'] as int, localRevision: r['local_revision'] as int, payloadVersion: r['payload_version'] as int, payloadJson: r['payload_json'] as String, status: SyncOperationStatus.values.byName(r['status'] as String), retryCount: r['retry_count'] as int, lastError: r['last_error'] as String?, createdAt: DateTime.fromMillisecondsSinceEpoch(r['created_at'] as int), updatedAt: DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int), acknowledgedAt: r['acknowledged_at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['acknowledged_at'] as int));
}
