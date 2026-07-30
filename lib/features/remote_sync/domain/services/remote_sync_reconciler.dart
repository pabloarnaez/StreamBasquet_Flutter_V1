import '../entities/remote_sync_models.dart';

class RemoteSyncReconciler {
  const RemoteSyncReconciler();

  SyncReconciliationResult compare({
    required int localSequence,
    required int remoteSequence,
    required bool remoteClosed,
    required bool hasConflict,
    required bool hasGap,
  }) {
    if (hasConflict) return SyncReconciliationResult.conflict;
    if (hasGap) return SyncReconciliationResult.gapDetected;
    if (remoteClosed) return SyncReconciliationResult.remoteClosed;
    if (localSequence == remoteSequence) {
      return SyncReconciliationResult.inSync;
    }
    return localSequence > remoteSequence
        ? SyncReconciliationResult.localAhead
        : SyncReconciliationResult.remoteAhead;
  }
}
