import 'dart:async';

import '../../domain/entities/remote_sync_models.dart';
import '../../domain/repositories/remote_sync_repositories.dart';

class SyncOutboxMemoryDataSource implements SyncOutboxRepository {
  SyncOutboxMemoryDataSource({this.maxOperations = 1000});
  final int maxOperations;
  final Map<String, PendingSyncOperation> _operations = {};
  final Map<String, StreamController<int>> _controllers = {};

  @override
  Future<PendingSyncOperation> enqueue(PendingSyncOperation operation) async {
    final existing = _operations.values.where(
      (item) =>
          item.matchId == operation.matchId &&
          item.envelope.idempotencyKey == operation.envelope.idempotencyKey,
    );
    if (existing.isNotEmpty) return existing.first;
    if (_operations.length >= maxOperations) {
      throw StateError('La outbox alcanzó su límite de $maxOperations.');
    }
    _operations[operation.id] = operation;
    _notify(operation.matchId);
    return operation;
  }

  @override
  Future<List<PendingSyncOperation>> getPending(
    String matchId, {
    int limit = 50,
  }) async {
    final result =
        _operations.values
            .where(
              (item) =>
                  item.matchId == matchId &&
                  item.status != SyncOperationStatus.succeeded &&
                  item.status != SyncOperationStatus.sending,
            )
            .toList()
          ..sort((a, b) {
            final bySequence = a.sourceSequence.compareTo(b.sourceSequence);
            if (bySequence != 0) return bySequence;
            if (a.type != b.type) {
              return a.type == SyncPayloadType.event ? -1 : 1;
            }
            return a.createdAt.compareTo(b.createdAt);
          });
    return List.unmodifiable(result.take(limit));
  }

  @override
  Future<void> markSending(String id, DateTime attemptedAt) => _update(
    id,
    (item) => item.copyWith(
      attempts: item.attempts + 1,
      status: SyncOperationStatus.sending,
      lastAttemptAt: attemptedAt,
      clearRetryAt: true,
      clearError: true,
    ),
  );

  @override
  Future<void> markSucceeded(String id) => _update(
    id,
    (item) => item.copyWith(
      status: SyncOperationStatus.succeeded,
      clearRetryAt: true,
      clearError: true,
    ),
  );

  @override
  Future<void> markFailed(String id, String error) => _update(
    id,
    (item) =>
        item.copyWith(status: SyncOperationStatus.failed, lastError: error),
  );

  @override
  Future<void> scheduleRetry(String id, DateTime nextRetryAt, String error) =>
      _update(
        id,
        (item) => item.copyWith(
          status: SyncOperationStatus.retryScheduled,
          nextRetryAt: nextRetryAt,
          lastError: error,
        ),
      );

  @override
  Future<void> removeAcknowledged(String matchId) async {
    _operations.removeWhere(
      (_, item) =>
          item.matchId == matchId &&
          item.status == SyncOperationStatus.succeeded,
    );
    _notify(matchId);
  }

  @override
  Stream<int> watchPendingCount(String matchId) {
    StreamSubscription<int>? subscription;
    late final StreamController<int> output;
    output = StreamController<int>(
      onListen: () {
        subscription = _controller(matchId).stream.listen(
          output.add,
          onError: output.addError,
          onDone: output.close,
        );
        output.add(_pendingCount(matchId));
      },
      onCancel: () => subscription?.cancel(),
    );
    return output.stream;
  }

  Future<void> _update(
    String id,
    PendingSyncOperation Function(PendingSyncOperation) update,
  ) async {
    final current = _operations[id];
    if (current == null) return;
    _operations[id] = update(current);
    _notify(current.matchId);
  }

  int _pendingCount(String matchId) =>
      _operations.values
          .where(
            (item) =>
                item.matchId == matchId &&
                item.status != SyncOperationStatus.succeeded,
          )
          .length;

  void _notify(String matchId) =>
      _controller(matchId).add(_pendingCount(matchId));

  StreamController<int> _controller(String matchId) => _controllers.putIfAbsent(
    matchId,
    () => StreamController<int>.broadcast(),
  );
}

class SyncConflictMemoryDataSource implements SyncConflictRepository {
  final Map<String, List<SyncConflict>> _items = {};
  @override
  Future<void> add(SyncConflict conflict) async =>
      _items.putIfAbsent(conflict.matchId, () => []).add(conflict);
  @override
  Future<List<SyncConflict>> getByMatchId(String matchId) async =>
      List.unmodifiable(_items[matchId] ?? const []);
}
