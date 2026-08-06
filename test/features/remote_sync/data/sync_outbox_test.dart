import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/sync_outbox_memory_data_source.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';

import '../remote_sync_test_helper.dart';

void main() {
  late SyncOutboxMemoryDataSource outbox;
  setUp(() => outbox = SyncOutboxMemoryDataSource(maxOperations: 10));

  test('enqueue deduplica por idempotency key', () async {
    await outbox.enqueue('org-test', pendingOperation(2));
    await outbox.enqueue('org-test', pendingOperation(2));
    expect(await outbox.getPending('org-test', 'match'), hasLength(1));
  });

  test('pending y contadores no filtran operaciones cross-tenant', () async {
    await outbox.enqueue('org-test', pendingOperation(2));
    expect(await outbox.getPending('org-other', 'match'), isEmpty);
    expect(await outbox.watchPendingCount('org-other', 'match').first, 0);
  });

  test('transiciones pending sending succeeded y remove', () async {
    final item = await outbox.enqueue('org-test', pendingOperation(2));
    await outbox.markSending('org-test', item.id, DateTime.utc(2026));
    var pending = await outbox.getPending('org-test', 'match');
    expect(pending, isEmpty);
    await outbox.markSucceeded('org-test', item.id);
    await outbox.removeAcknowledged('org-test', 'match');
    expect(await outbox.getPending('org-test', 'match'), isEmpty);
  });

  test('failed y retry conservan operaciÃ³n y attempts', () async {
    final item = await outbox.enqueue('org-test', pendingOperation(2));
    await outbox.markSending('org-test', item.id, DateTime.utc(2026));
    await outbox.markFailed('org-test', item.id, 'permanent');
    var pending = await outbox.getPending('org-test', 'match');
    expect(pending.single.status, SyncOperationStatus.failed);
    expect(pending.single.attempts, 1);
    await outbox.scheduleRetry(
      'org-test',
      item.id,
      DateTime.utc(2026).add(const Duration(seconds: 1)),
      'retry',
    );
    pending = await outbox.getPending('org-test', 'match');
    expect(pending.single.status, SyncOperationStatus.retryScheduled);
  });

  test('ordena eventos y snapshot final sin saltar secuencias', () async {
    final snapshotEnvelope = eventEnvelope(3);
    await outbox.enqueue(
      'org-test',
      PendingSyncOperation(
        id: 'snapshot',
        organizationId: 'org-test',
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
    await outbox.enqueue('org-test', pendingOperation(3));
    await outbox.enqueue('org-test', pendingOperation(2));
    final pending = await outbox.getPending('org-test', 'match');
    expect(pending.map((item) => item.sourceSequence), [2, 3, 3]);
    expect(pending[1].type, SyncPayloadType.event);
    expect(pending[2].type, SyncPayloadType.snapshot);
  });

  test('watchPendingCount reacciona y lÃ­mite aplica backpressure', () async {
    final counts = StreamIterator(
      outbox.watchPendingCount('org-test', 'match'),
    );
    expect(await counts.moveNext(), isTrue);
    expect(counts.current, 0);
    final update = counts.moveNext();
    await outbox.enqueue('org-test', pendingOperation(2));
    expect(await update, isTrue);
    expect(counts.current, 1);
    await counts.cancel();

    final limited = SyncOutboxMemoryDataSource(maxOperations: 1);
    await limited.enqueue('org-test', pendingOperation(2));
    expect(
      () => limited.enqueue('org-test', pendingOperation(3)),
      throwsA(isA<StateError>()),
    );
  });
}
