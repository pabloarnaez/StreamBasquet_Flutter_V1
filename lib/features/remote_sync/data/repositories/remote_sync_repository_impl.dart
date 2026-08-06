import 'dart:async';

import '../../../live_match_events/domain/entities/live_match_models.dart';
import '../../../live_match_events/domain/repositories/live_match_repository.dart';
import '../../domain/entities/remote_sync_models.dart';
import '../../domain/exceptions/remote_sync_exception.dart';
import '../../domain/repositories/remote_sync_repositories.dart';
import '../../domain/services/sync_services.dart';
import '../serializers/remote_sync_serializers.dart';

class RemoteSyncRepositoryImpl implements RemoteSyncRepository {
  RemoteSyncRepositoryImpl({
    required this.organizationId,
    required this.localFeed,
    required this.remote,
    required this.outbox,
    required this.conflictRepository,
    required this.connectivity,
    required this.clock,
    required this.observability,
    this.retryPolicy = const RetryPolicy(),
    this.envelopeFactory = const SyncEnvelopeFactory(),
    this.sourceDeviceId = 'local-device',
    this.batchSize = 20,
  }) : assert(organizationId != '');

  final String organizationId;
  final LiveMatchRepository localFeed;
  final RemoteLiveMatchDataSource remote;
  final SyncOutboxRepository outbox;
  final SyncConflictRepository conflictRepository;
  final ConnectivityService connectivity;
  final SyncClock clock;
  final SyncObservability observability;
  final RetryPolicy retryPolicy;
  final SyncEnvelopeFactory envelopeFactory;
  final String sourceDeviceId;
  final int batchSize;

  final Map<String, RemoteSyncSession> _sessions = {};
  final Map<String, StreamController<RemoteSyncSession?>> _controllers = {};
  final Map<String, Future<RemoteSyncSession>> _workers = {};
  final Map<String, Set<String>> _acknowledgedKeys = {};

  @override
  Future<RemoteSyncSession> initialize(String tenantId, String matchId) async {
    _validateTenant(tenantId);
    _validateMatchId(matchId);
    final current = _sessions[matchId];
    if (current != null) return current;
    final snapshot = await localFeed.getSnapshot(organizationId, matchId);
    if (snapshot == null) {
      throw const RemoteSyncException(
        'No existe feed público local.',
        SyncFailureType.permanent,
      );
    }
    final session = RemoteSyncSession(
      organizationId: organizationId,
      matchId: matchId,
      status: RemoteSyncStatus.idle,
      localSourceSequence: snapshot.lastSourceSequence,
      remoteSourceSequence: 0,
      pendingCount: 0,
      failedCount: 0,
      retryCount: 0,
      connectionState: connectivity.current,
    );
    _save(session);
    return session;
  }

  @override
  Future<RemoteSyncSession> synchronize(String tenantId, String matchId) {
    _validateTenant(tenantId);
    final existing = _workers[matchId];
    if (existing != null) return existing;
    final worker = _synchronize(matchId);
    _workers[matchId] = worker;
    return worker.whenComplete(() {
      if (identical(_workers[matchId], worker)) _workers.remove(matchId);
    });
  }

  Future<RemoteSyncSession> _synchronize(String matchId) async {
    var session = await initialize(organizationId, matchId);
    final now = clock.now();
    await _enqueueLocalProjection(matchId);
    final queued = await outbox.getPending(
      organizationId,
      matchId,
      limit: batchSize,
    );
    if (connectivity.current == RemoteConnectionState.offline) {
      session = session.copyWith(
        status: RemoteSyncStatus.offline,
        connectionState: RemoteConnectionState.offline,
        lastAttemptAt: now,
        pendingCount: queued.length,
      );
      _save(session);
      return session;
    }
    _record('syncStarted', matchId);
    session = session.copyWith(
      status: RemoteSyncStatus.connecting,
      connectionState: connectivity.current,
      lastAttemptAt: now,
      clearError: true,
    );
    _save(session);
    try {
      await remote.connect(organizationId, matchId);
      final reconciliation = await reconcile(organizationId, matchId);
      if (reconciliation == SyncReconciliationResult.conflict ||
          reconciliation == SyncReconciliationResult.gapDetected ||
          reconciliation == SyncReconciliationResult.remoteClosed) {
        return _sessions[matchId]!;
      }
      session = _sessions[matchId]!.copyWith(status: RemoteSyncStatus.syncing);
      _save(session);
      await _drainOutbox(matchId);
      final pending = await outbox.getPending(
        organizationId,
        matchId,
        limit: batchSize,
      );
      final cursor = await remote.fetchCursor(organizationId, matchId);
      final snapshot = await localFeed.getSnapshot(organizationId, matchId);
      final failed = pending.where(
        (item) => item.status == SyncOperationStatus.failed,
      );
      var status =
          pending.isEmpty
              ? RemoteSyncStatus.synchronized
              : failed.isNotEmpty
              ? RemoteSyncStatus.error
              : RemoteSyncStatus.retryScheduled;
      DateTime? closedAt;
      if (pending.isEmpty && snapshot?.status == LiveMatchFeedStatus.finished) {
        await remote.closeMatch(organizationId, matchId);
        status = RemoteSyncStatus.finished;
        closedAt = clock.now();
        _record('remoteClosed', matchId);
      }
      session = _sessions[matchId]!.copyWith(
        status: status,
        localSourceSequence: snapshot?.lastSourceSequence ?? 0,
        remoteSourceSequence: cursor.lastAcceptedSourceSequence,
        pendingCount: pending.length,
        failedCount: failed.length,
        lastSuccessfulSyncAt:
            pending.isEmpty ? clock.now() : session.lastSuccessfulSyncAt,
        connectionState: connectivity.current,
        closedAt: closedAt,
        clearError: pending.isEmpty,
      );
      _save(session);
      if (pending.isEmpty) _record('syncRecovered', matchId);
      return session;
    } on RemoteSyncException catch (error) {
      return _handleTopLevelFailure(session, error);
    }
  }

  Future<void> _enqueueLocalProjection(String matchId) async {
    final snapshot = await localFeed.getSnapshot(organizationId, matchId);
    if (snapshot == null) return;
    final events = await localFeed.getEventsAfter(organizationId, matchId, 0);
    final acknowledged = _acknowledgedKeys.putIfAbsent(matchId, () => {});
    for (final event in events) {
      final envelope = envelopeFactory.forEvent(
        event,
        sourceDeviceId: sourceDeviceId,
        createdAt: event.occurredAt,
      );
      if (acknowledged.contains(envelope.idempotencyKey)) continue;
      await outbox.enqueue(
        organizationId,
        PendingSyncOperation(
          id: envelope.envelopeId,
          organizationId: organizationId,
          matchId: matchId,
          type: SyncPayloadType.event,
          sourceEventId: event.sourceEventId,
          sourceSequence: event.sourceSequence,
          envelope: envelope,
          attempts: 0,
          status: SyncOperationStatus.pending,
          createdAt: event.occurredAt,
        ),
      );
    }
    final snapshotEnvelope = envelopeFactory.forSnapshot(
      snapshot,
      sourceDeviceId: sourceDeviceId,
      createdAt: snapshot.generatedAt,
    );
    if (!acknowledged.contains(snapshotEnvelope.idempotencyKey)) {
      await outbox.enqueue(
        organizationId,
        PendingSyncOperation(
          id: snapshotEnvelope.envelopeId,
          organizationId: organizationId,
          matchId: matchId,
          type: SyncPayloadType.snapshot,
          sourceSequence: snapshot.lastSourceSequence,
          envelope: snapshotEnvelope,
          attempts: 0,
          status: SyncOperationStatus.pending,
          createdAt: snapshot.generatedAt,
        ),
      );
    }
  }

  Future<void> _drainOutbox(String matchId) async {
    final operations = await outbox.getPending(
      organizationId,
      matchId,
      limit: batchSize,
    );
    for (final operation in operations) {
      final nextRetryAt = operation.nextRetryAt;
      if (nextRetryAt != null && nextRetryAt.isAfter(clock.now())) break;
      await outbox.markSending(organizationId, operation.id, clock.now());
      _record('batchSent', matchId, {'operationId': operation.id});
      try {
        if (operation.type == SyncPayloadType.event) {
          await remote.publishEvents(organizationId, [operation.envelope]);
        } else {
          await remote.publishSnapshot(organizationId, operation.envelope);
        }
        _acknowledgedKeys
            .putIfAbsent(matchId, () => {})
            .add(operation.envelope.idempotencyKey);
        await outbox.markSucceeded(organizationId, operation.id);
        _record('batchAcknowledged', matchId, {'operationId': operation.id});
      } on RemoteSyncException catch (error) {
        final attempt = operation.attempts + 1;
        if (error.retryable && attempt < retryPolicy.maxAttempts) {
          final retryAt = clock.now().add(
            retryPolicy.delayForAttempt(attempt + 1),
          );
          await outbox.scheduleRetry(
            organizationId,
            operation.id,
            retryAt,
            error.message,
          );
          _record('retryScheduled', matchId, {
            'operationId': operation.id,
            'attempt': attempt,
          });
        } else {
          await outbox.markFailed(organizationId, operation.id, error.message);
          _record('syncFailed', matchId, {'type': error.type.name});
          if (error.type == SyncFailureType.conflict ||
              error.type == SyncFailureType.remoteClosed ||
              error.type == SyncFailureType.sequenceGap) {
            await _registerFailureConflict(matchId, operation, error);
          }
        }
        break;
      }
    }
    await outbox.removeAcknowledged(organizationId, matchId);
  }

  @override
  Future<SyncReconciliationResult> reconcile(
    String tenantId,
    String matchId,
  ) async {
    _validateTenant(tenantId);
    final localSnapshot = await localFeed.getSnapshot(organizationId, matchId);
    if (localSnapshot == null) {
      throw const RemoteSyncException(
        'Feed local inexistente.',
        SyncFailureType.permanent,
      );
    }
    final remoteFeed =
        await remote.watchRemoteFeed(organizationId, matchId).first;
    final remoteCursor = remoteFeed.cursor;
    if (remoteFeed.closed) {
      if (localSnapshot.status != LiveMatchFeedStatus.finished) {
        await _addConflict(
          matchId,
          localSnapshot.lastSourceSequence,
          remoteCursor.lastAcceptedSourceSequence,
          SyncConflictType.remoteClosed,
          {'message': 'Remoto cerrado con feed local mutable.'},
        );
        _setSpecialStatus(matchId, RemoteSyncStatus.conflict, 'remoteClosed');
        return SyncReconciliationResult.conflict;
      }
      _setSpecialStatus(matchId, RemoteSyncStatus.finished, null);
      return SyncReconciliationResult.remoteClosed;
    }
    final localEvents = await localFeed.getEventsAfter(
      organizationId,
      matchId,
      0,
    );
    final localBySequence = {
      for (final event in localEvents) event.sourceSequence: event,
    };
    const eventSerializer = PublicMatchEventSerializer();
    for (final remoteEnvelope in remoteFeed.events) {
      final remoteEvent = eventSerializer.decode(remoteEnvelope.payload);
      final local = localBySequence[remoteEvent.sourceSequence];
      if (local != null &&
          (local.sourceEventId != remoteEvent.sourceEventId ||
              const StableChecksum().of(eventSerializer.encode(local)) !=
                  remoteEnvelope.checksum)) {
        await _addConflict(
          matchId,
          local.sourceSequence,
          remoteEvent.sourceSequence,
          SyncConflictType.incompatibleHistory,
          {'remoteEventId': remoteEvent.sourceEventId},
        );
        _setSpecialStatus(matchId, RemoteSyncStatus.conflict, 'history');
        return SyncReconciliationResult.conflict;
      }
    }
    final localSequence = localSnapshot.lastSourceSequence;
    final remoteSequence = remoteCursor.lastAcceptedSourceSequence;
    final result =
        localSequence == remoteSequence
            ? SyncReconciliationResult.inSync
            : localSequence > remoteSequence
            ? SyncReconciliationResult.localAhead
            : SyncReconciliationResult.remoteAhead;
    final current =
        _sessions[matchId] ?? await initialize(organizationId, matchId);
    _save(
      current.copyWith(
        localSourceSequence: localSequence,
        remoteSourceSequence: remoteSequence,
      ),
    );
    return result;
  }

  @override
  Future<RemoteSyncSession> retryPending(String tenantId, String matchId) =>
      synchronize(tenantId, matchId);

  @override
  Future<RemoteSyncSession?> getStatus(String tenantId, String matchId) async {
    _validateTenant(tenantId);
    return _sessions[matchId];
  }

  @override
  Stream<RemoteSyncSession?> watchStatus(
    String tenantId,
    String matchId,
  ) async* {
    _validateTenant(tenantId);
    yield _sessions[matchId];
    yield* _controller(matchId).stream;
  }

  @override
  Future<void> disconnect(String tenantId, String matchId) async {
    _validateTenant(tenantId);
    await remote.disconnect(organizationId, matchId);
    final current = _sessions[matchId];
    if (current != null) {
      _save(
        current.copyWith(
          status: RemoteSyncStatus.offline,
          connectionState: RemoteConnectionState.offline,
        ),
      );
    }
  }

  @override
  Future<List<PendingSyncOperation>> pendingOperations(
    String tenantId,
    String matchId,
  ) {
    _validateTenant(tenantId);
    return outbox.getPending(organizationId, matchId, limit: batchSize);
  }

  @override
  Future<List<SyncConflict>> conflicts(String tenantId, String matchId) {
    _validateTenant(tenantId);
    return conflictRepository.getByMatchId(organizationId, matchId);
  }

  @override
  Future<RemoteSyncCursor> remoteCursor(String tenantId, String matchId) {
    _validateTenant(tenantId);
    return remote.fetchCursor(organizationId, matchId);
  }

  Future<RemoteSyncSession> _handleTopLevelFailure(
    RemoteSyncSession session,
    RemoteSyncException error,
  ) async {
    final status = switch (error.type) {
      SyncFailureType.transient ||
      SyncFailureType.timeout => RemoteSyncStatus.retryScheduled,
      SyncFailureType.conflict => RemoteSyncStatus.conflict,
      SyncFailureType.sequenceGap => RemoteSyncStatus.sequenceGap,
      SyncFailureType.remoteClosed => RemoteSyncStatus.finished,
      _ => RemoteSyncStatus.error,
    };
    final pending = await outbox.getPending(
      organizationId,
      session.matchId,
      limit: batchSize,
    );
    final updated = session.copyWith(
      status: status,
      pendingCount: pending.length,
      retryCount: session.retryCount + (error.retryable ? 1 : 0),
      errorCode: error.type.name,
      connectionState:
          error.retryable
              ? RemoteConnectionState.offline
              : connectivity.current,
    );
    _save(updated);
    _record('syncFailed', session.matchId, {'type': error.type.name});
    return updated;
  }

  Future<void> _registerFailureConflict(
    String matchId,
    PendingSyncOperation operation,
    RemoteSyncException error,
  ) => _addConflict(
    matchId,
    operation.sourceSequence,
    _sessions[matchId]?.remoteSourceSequence ?? 0,
    error.type == SyncFailureType.remoteClosed
        ? SyncConflictType.remoteClosed
        : error.type == SyncFailureType.sequenceGap
        ? SyncConflictType.sequenceMismatch
        : SyncConflictType.checksumMismatch,
    {'operationId': operation.id, 'error': error.message},
  );

  Future<void> _addConflict(
    String matchId,
    int local,
    int remoteSequence,
    SyncConflictType type,
    Map<String, Object?> details,
  ) async {
    await conflictRepository.add(
      organizationId,
      SyncConflict(
        organizationId: organizationId,
        matchId: matchId,
        localSequence: local,
        remoteSequence: remoteSequence,
        type: type,
        detectedAt: clock.now(),
        details: details,
      ),
    );
    _record('conflictDetected', matchId, {'type': type.name});
  }

  void _setSpecialStatus(
    String matchId,
    RemoteSyncStatus status,
    String? error,
  ) {
    final current = _sessions[matchId];
    if (current != null) {
      _save(current.copyWith(status: status, errorCode: error));
    }
  }

  void _record(
    String type,
    String matchId, [
    Map<String, Object?> data = const {},
  ]) => observability.record(
    SyncLogEntry(
      type: type,
      matchId: matchId,
      occurredAt: clock.now(),
      data: data,
    ),
  );

  void _save(RemoteSyncSession session) {
    _sessions[session.matchId] = session;
    _controller(session.matchId).add(session);
  }

  StreamController<RemoteSyncSession?> _controller(String matchId) =>
      _controllers.putIfAbsent(
        matchId,
        () => StreamController<RemoteSyncSession?>.broadcast(),
      );

  void _validateMatchId(String matchId) {
    if (matchId.trim().isEmpty) {
      throw const RemoteSyncException(
        'ID de partido inválido.',
        SyncFailureType.permanent,
      );
    }
  }

  void _validateTenant(String tenantId) {
    if (tenantId.trim().isEmpty || tenantId != organizationId) {
      throw StateError('Contexto tenant invÃ¡lido para RemoteSync.');
    }
  }
}
