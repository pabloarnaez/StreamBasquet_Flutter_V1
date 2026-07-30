import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/sync_outbox_memory_data_source.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';

import '../remote_sync_test_helper.dart';

void main() {
  late SyncOutboxMemoryDataSource outbox;
  setUp(() => outbox = SyncOutboxMemoryDataSource(maxOperations: 10));

  test('enqueue deduplica por idempotency key', () async {
    await outbox.enqueue(pendingOperation(2));
    await outbox.enqueue(pendingOperation(2));
    expect(await outbox.getPending('match'), hasLength(1));
  });

  test('transiciones pending sending succeeded y remove', () async {
    final item = await outbox.enqueue(pendingOperation(2));
    await outbox.markSending(item.id, DateTime.utc(2026));
    var pending = await outbox.getPending('match');
    expect(pending, isEmpty);
    await outbox.markSucceeded(item.id);
    await outbox.removeAcknowledged('match');
    expect(await outbox.getPending('match'), isEmpty);
  });

  test('failed y retry conservan operación y attempts', () async {
    final item = await outbox.enqueue(pendingOperation(2));
    await outbox.markSending(item.id, DateTime.utc(2026));
    await outbox.markFailed(item.id, 'permanent');
    var pending = await outbox.getPending('match');
    expect(pending.single.status, SyncOperationStatus.failed);
    expect(pending.single.attempts, 1);
    await outbox.scheduleRetry(
      item.id,
      DateTime.utc(2026).add(const Duration(seconds: 1)),
      'retry',
    );
    pending = await outbox.getPending('match');
    expect(pending.single.status, SyncOperationStatus.retryScheduled);
  });

  test('ordena eventos y snapshot final sin saltar secuencias', () async {
    final snapshotEnvelope = eventEnvelope(3);
    await outbox.enqueue(
      PendingSyncOperation(
        id: 'snapshot',
        matchId: 'match',
        type: SyncPayloadType.snapshot,
        sourceSequence: 3,
        envelope: SyncEnvelope(
          schemaVersion: snapshotEnvelope.schemaVersion,
          envelopeId: 'snapshot',
          matchId: 'match',
          sourceDeviceId: 'device',
          createdAt: DateTime.utc(2025),
          payloadType: SyncPayloadType.snapshot,
          payload: const {'matchId': 'match'},
          checksum: 'checksum',
          idempotencyKey: 'snapshot-key',
        ),
        attempts: 0,
        status: SyncOperationStatus.pending,
        createdAt: DateTime.utc(2025),
      ),
    );
    await outbox.enqueue(pendingOperation(3));
    await outbox.enqueue(pendingOperation(2));
    final pending = await outbox.getPending('match');
    expect(pending.map((item) => item.sourceSequence), [2, 3, 3]);
    expect(pending[1].type, SyncPayloadType.event);
    expect(pending[2].type, SyncPayloadType.snapshot);
  });

  test('watchPendingCount reacciona y límite aplica backpressure', () async {
    final counts = StreamIterator(outbox.watchPendingCount('match'));
    expect(await counts.moveNext(), isTrue);
    expect(counts.current, 0);
    final update = counts.moveNext();
    await outbox.enqueue(pendingOperation(2));
    expect(await update, isTrue);
    expect(counts.current, 1);
    await counts.cancel();

    final limited = SyncOutboxMemoryDataSource(maxOperations: 1);
    await limited.enqueue(pendingOperation(2));
    expect(
      () => limited.enqueue(pendingOperation(3)),
      throwsA(isA<StateError>()),
    );
  });
}
