enum SyncOperationStatus { pending, processing, acknowledged, retryScheduled, conflict, blocked, cancelled, requiresAuthentication }

enum SyncOperationType { create, update, delete }

enum SyncEntityType { profile, account, category, transaction, savingGoal, savingGoalEvent, recurringPlan, recurringOccurrence, calendarEvent, preference }

class SyncOperation {
  const SyncOperation({required this.id, required this.profileId, required this.entityType, required this.entityId, required this.operationType, required this.mutationGroupId, required this.baseServerRevision, required this.localRevision, required this.payloadVersion, required this.payloadJson, required this.status, required this.retryCount, required this.createdAt, required this.updatedAt, this.lastError, this.acknowledgedAt});
  final String id, profileId, entityId, mutationGroupId, payloadJson;
  final SyncEntityType entityType;
  final SyncOperationType operationType;
  final int baseServerRevision, localRevision, payloadVersion, retryCount;
  final SyncOperationStatus status;
  final DateTime createdAt, updatedAt;
  final String? lastError;
  final DateTime? acknowledgedAt;
}

class SyncEndpointConfig {
  const SyncEndpointConfig(this.baseUrl);
  final String baseUrl;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  bool get isSafe {
    final uri = Uri.tryParse(baseUrl.trim());
    if (uri == null || uri.host.isEmpty) return false;
    return uri.scheme == 'https' || const {'localhost', '127.0.0.1', '::1'}.contains(uri.host);
  }

  String? get validationError {
    if (!isConfigured) return 'A server endpoint has not been configured.';
    if (!isSafe) return 'Use HTTPS, except for a local development server.';
    return null;
  }
}
