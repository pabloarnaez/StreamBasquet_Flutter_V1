import '../entities/remote_sync_models.dart';

abstract interface class RemoteLiveMatchDataSource {
  Future<void> connect(String organizationId, String matchId);
  Future<void> disconnect(String organizationId, String matchId);
  Future<SyncAcknowledgement> publishSnapshot(
    String organizationId,
    SyncEnvelope envelope,
  );
  Future<List<SyncAcknowledgement>> publishEvents(
    String organizationId,
    List<SyncEnvelope> envelopes,
  );
  Future<SyncEnvelope?> fetchSnapshot(String organizationId, String matchId);
  Future<List<SyncEnvelope>> fetchEventsAfter(
    String organizationId,
    String matchId,
    int sourceSequence,
  );
  Future<RemoteSyncCursor> fetchCursor(String organizationId, String matchId);
  Stream<RemoteFeedState> watchRemoteFeed(
    String organizationId,
    String matchId,
  );
  Future<void> closeMatch(String organizationId, String matchId);
}

abstract interface class SyncOutboxRepository {
  Future<PendingSyncOperation> enqueue(
    String organizationId,
    PendingSyncOperation operation,
  );
  Future<List<PendingSyncOperation>> getPending(
    String organizationId,
    String matchId, {
    int limit = 50,
  });
  Future<void> markSending(
    String organizationId,
    String id,
    DateTime attemptedAt,
  );
  Future<void> markSucceeded(String organizationId, String id);
  Future<void> markFailed(String organizationId, String id, String error);
  Future<void> scheduleRetry(
    String organizationId,
    String id,
    DateTime nextRetryAt,
    String error,
  );
  Future<void> removeAcknowledged(String organizationId, String matchId);
  Stream<int> watchPendingCount(String organizationId, String matchId);
}

abstract interface class SyncConflictRepository {
  Future<void> add(String organizationId, SyncConflict conflict);
  Future<List<SyncConflict>> getByMatchId(
    String organizationId,
    String matchId,
  );
}

abstract interface class RemoteSyncRepository {
  Future<RemoteSyncSession> initialize(String organizationId, String matchId);
  Future<RemoteSyncSession> synchronize(String organizationId, String matchId);
  Future<SyncReconciliationResult> reconcile(
    String organizationId,
    String matchId,
  );
  Future<RemoteSyncSession> retryPending(String organizationId, String matchId);
  Future<RemoteSyncSession?> getStatus(String organizationId, String matchId);
  Stream<RemoteSyncSession?> watchStatus(String organizationId, String matchId);
  Future<void> disconnect(String organizationId, String matchId);
  Future<List<PendingSyncOperation>> pendingOperations(
    String organizationId,
    String matchId,
  );
  Future<List<SyncConflict>> conflicts(String organizationId, String matchId);
  Future<RemoteSyncCursor> remoteCursor(String organizationId, String matchId);
}
