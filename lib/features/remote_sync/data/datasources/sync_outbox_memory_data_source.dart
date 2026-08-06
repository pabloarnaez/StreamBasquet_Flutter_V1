import 'dart:async';

import '../../domain/entities/remote_sync_models.dart';
import '../../domain/repositories/remote_sync_repositories.dart';
import '../../../../core/errors/tenant_exception.dart';

class SyncOutboxMemoryDataSource implements SyncOutboxRepository {
  SyncOutboxMemoryDataSource({this.maxOperations = 1000});
  final int maxOperations;
  final Map<String, PendingSyncOperation> _operations = {};
  final Map<String, StreamController<int>> _controllers = {};

  @override
  Future<PendingSyncOperation> enqueue(
    String organizationId,
    PendingSyncOperation operation,
  ) async {
    requireOrganizationId(organizationId);
    if (operation.organizationId != organizationId)
      throw const TenantMismatch();
    final existing = _operations.values.where(
      (item) =>
          item.matchId == operation.matchId &&
          item.organizationId == operation.organizationId &&
          item.envelope.idempotencyKey == operation.envelope.idempotencyKey,
    );
    if (existing.isNotEmpty) return existing.first;
    if (_operations.length >= maxOperations) {
      throw StateError('La outbox alcanzó su límite de $maxOperations.');
    }
    _operations[_operationKey(operation.organizationId, operation.id)] =
        operation;
    _notify(operation.organizationId, operation.matchId);
    return operation;
  }

  @override
  Future<List<PendingSyncOperation>> getPending(
    String organizationId,
    String matchId, {
    int limit = 50,
  }) async {
    final result =
        _operations.values
            .where(
              (item) =>
                  item.matchId == matchId &&
                  item.organizationId == _required(organizationId) &&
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
  Future<void> markSending(
    String organizationId,
    String id,
    DateTime attemptedAt,
  ) => _update(
    organizationId,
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
  Future<void> markSucceeded(String organizationId, String id) => _update(
    organizationId,
    id,
    (item) => item.copyWith(
      status: SyncOperationStatus.succeeded,
      clearRetryAt: true,
      clearError: true,
    ),
  );

  @override
  Future<void> markFailed(String organizationId, String id, String error) =>
      _update(
        organizationId,
        id,
        (item) =>
            item.copyWith(status: SyncOperationStatus.failed, lastError: error),
      );

  @override
  Future<void> scheduleRetry(
    String organizationId,
    String id,
    DateTime nextRetryAt,
    String error,
  ) => _update(
    organizationId,
    id,
    (item) => item.copyWith(
      status: SyncOperationStatus.retryScheduled,
      nextRetryAt: nextRetryAt,
      lastError: error,
    ),
  );

  @override
  Future<void> removeAcknowledged(String organizationId, String matchId) async {
    _operations.removeWhere(
      (_, item) =>
          item.matchId == matchId &&
          item.organizationId == _required(organizationId) &&
          item.status == SyncOperationStatus.succeeded,
    );
    _notify(organizationId, matchId);
  }

  @override
  Stream<int> watchPendingCount(String organizationId, String matchId) {
    _required(organizationId);
    StreamSubscription<int>? subscription;
    late final StreamController<int> output;
    output = StreamController<int>(
      onListen: () {
        subscription = _controller(organizationId, matchId).stream.listen(
          output.add,
          onError: output.addError,
          onDone: output.close,
        );
        output.add(_pendingCount(organizationId, matchId));
      },
      onCancel: () => subscription?.cancel(),
    );
    return output.stream;
  }

  Future<void> _update(
    String organizationId,
    String id,
    PendingSyncOperation Function(PendingSyncOperation) update,
  ) async {
    final current = _operations[_operationKey(_required(organizationId), id)];
    if (current == null) return;
    _operations[_operationKey(organizationId, id)] = update(current);
    _notify(organizationId, current.matchId);
  }

  int _pendingCount(String organizationId, String matchId) =>
      _operations.values
          .where(
            (item) =>
                item.matchId == matchId &&
                item.organizationId == organizationId &&
                item.status != SyncOperationStatus.succeeded,
          )
          .length;

  void _notify(String organizationId, String matchId) => _controller(
    organizationId,
    matchId,
  ).add(_pendingCount(organizationId, matchId));

  StreamController<int> _controller(String organizationId, String matchId) =>
      _controllers.putIfAbsent(
        '$organizationId|$matchId',
        () => StreamController<int>.broadcast(),
      );

  String _operationKey(String organizationId, String id) =>
      '$organizationId|$id';

  String _required(String value) {
    if (value.trim().isEmpty)
      throw ArgumentError.value(value, 'organizationId');
    return value;
  }
}

class SyncConflictMemoryDataSource implements SyncConflictRepository {
  final Map<String, List<SyncConflict>> _items = {};
  @override
  Future<void> add(String organizationId, SyncConflict conflict) async {
    requireOrganizationId(organizationId);
    if (conflict.organizationId != organizationId) throw const TenantMismatch();
    _items
        .putIfAbsent('$organizationId|${conflict.matchId}', () => [])
        .add(conflict);
  }

  @override
  Future<List<SyncConflict>> getByMatchId(
    String organizationId,
    String matchId,
  ) async {
    if (organizationId.trim().isEmpty || matchId.trim().isEmpty) {
      throw ArgumentError('Tenant y partido requeridos.');
    }
    return List.unmodifiable(_items['$organizationId|$matchId'] ?? const []);
  }
}
