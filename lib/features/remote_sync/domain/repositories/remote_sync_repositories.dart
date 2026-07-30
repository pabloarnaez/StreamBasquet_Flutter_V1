import '../entities/remote_sync_models.dart';

abstract interface class RemoteLiveMatchDataSource {
  Future<void> connect(String matchId);
  Future<void> disconnect(String matchId);
  Future<SyncAcknowledgement> publishSnapshot(SyncEnvelope envelope);
  Future<List<SyncAcknowledgement>> publishEvents(List<SyncEnvelope> envelopes);
  Future<SyncEnvelope?> fetchSnapshot(String matchId);
  Future<List<SyncEnvelope>> fetchEventsAfter(
    String matchId,
    int sourceSequence,
  );
  Future<RemoteSyncCursor> fetchCursor(String matchId);
  Stream<RemoteFeedState> watchRemoteFeed(String matchId);
  Future<void> closeMatch(String matchId);
}

abstract interface class SyncOutboxRepository {
  Future<PendingSyncOperation> enqueue(PendingSyncOperation operation);
  Future<List<PendingSyncOperation>> getPending(
    String matchId, {
    int limit = 50,
  });
  Future<void> markSending(String id, DateTime attemptedAt);
  Future<void> markSucceeded(String id);
  Future<void> markFailed(String id, String error);
  Future<void> scheduleRetry(String id, DateTime nextRetryAt, String error);
  Future<void> removeAcknowledged(String matchId);
  Stream<int> watchPendingCount(String matchId);
}

abstract interface class SyncConflictRepository {
  Future<void> add(SyncConflict conflict);
  Future<List<SyncConflict>> getByMatchId(String matchId);
}

abstract interface class RemoteSyncRepository {
  Future<RemoteSyncSession> initialize(String matchId);
  Future<RemoteSyncSession> synchronize(String matchId);
  Future<SyncReconciliationResult> reconcile(String matchId);
  Future<RemoteSyncSession> retryPending(String matchId);
  Future<RemoteSyncSession?> getStatus(String matchId);
  Stream<RemoteSyncSession?> watchStatus(String matchId);
  Future<void> disconnect(String matchId);
  Future<List<PendingSyncOperation>> pendingOperations(String matchId);
  Future<List<SyncConflict>> conflicts(String matchId);
  Future<RemoteSyncCursor> remoteCursor(String matchId);
}
