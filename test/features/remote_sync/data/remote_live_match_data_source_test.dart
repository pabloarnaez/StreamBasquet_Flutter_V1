import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/in_memory_remote_live_match_data_source.dart';
import 'package:stream_basquet/features/remote_sync/data/serializers/remote_sync_serializers.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';
import 'package:stream_basquet/features/remote_sync/domain/exceptions/remote_sync_exception.dart';

import '../remote_sync_test_helper.dart';

void main() {
  late FakeSyncClock clock;
  late InMemoryRemoteLiveMatchDataSource remote;

  setUp(() {
    clock = FakeSyncClock(DateTime.utc(2026, 7, 30, 12));
    remote = InMemoryRemoteLiveMatchDataSource(now: clock.now);
  });

  test('publica eventos ordenados, cursor y getEventsAfter', () async {
    await remote.connect('org-test', 'match');
    final acknowledgements = await remote.publishEvents('org-test', [
      eventEnvelope(2),
      eventEnvelope(3),
    ]);
    expect(acknowledgements, hasLength(2));
    expect(
      (await remote.fetchCursor(
        'org-test',
        'match',
      )).lastAcceptedSourceSequence,
      3,
    );
    expect(await remote.fetchEventsAfter('org-test', 'match', 2), hasLength(1));
  });

  test('idempotency key repetida devuelve ack sin duplicar', () async {
    await remote.connect('org-test', 'match');
    final first =
        (await remote.publishEvents('org-test', [eventEnvelope(2)])).single;
    final second =
        (await remote.publishEvents('org-test', [eventEnvelope(2)])).single;
    expect(second.duplicate, isTrue);
    expect(second.cursor, first.cursor);
    expect(await remote.fetchEventsAfter('org-test', 'match', 0), hasLength(1));
  });

  test('timeout despuÃ©s de acceptance se recupera idempotentemente', () async {
    await remote.connect('org-test', 'match');
    remote.timeoutAfterAcceptance = true;
    await expectLater(
      remote.publishEvents('org-test', [eventEnvelope(2)]),
      throwsA(
        isA<RemoteSyncException>().having(
          (error) => error.type,
          'type',
          SyncFailureType.timeout,
        ),
      ),
    );
    final retry =
        (await remote.publishEvents('org-test', [eventEnvelope(2)])).single;
    expect(retry.duplicate, isTrue);
    expect(await remote.fetchEventsAfter('org-test', 'match', 0), hasLength(1));
  });

  test('offline, fallo y timeout inyectados son observables', () async {
    remote.online = false;
    await expectLater(
      remote.connect('org-test', 'match'),
      throwsA(isA<RemoteSyncException>()),
    );
    remote.online = true;
    remote.failNextRequest = true;
    await expectLater(
      remote.connect('org-test', 'match'),
      throwsA(isA<RemoteSyncException>()),
    );
    remote.timeoutNextRequest = true;
    await expectLater(
      remote.connect('org-test', 'match'),
      throwsA(isA<RemoteSyncException>()),
    );
  });

  test('rechaza batch fuera de orden y evento configurado', () async {
    await remote.connect('org-test', 'match');
    await expectLater(
      remote.publishEvents('org-test', [eventEnvelope(3), eventEnvelope(2)]),
      throwsA(
        isA<RemoteSyncException>().having(
          (error) => error.type,
          'type',
          SyncFailureType.sequenceGap,
        ),
      ),
    );
    remote.rejectNextEvent = true;
    await expectLater(
      remote.publishEvents('org-test', [eventEnvelope(2)]),
      throwsA(
        isA<RemoteSyncException>().having(
          (error) => error.retryable,
          'retryable',
          isFalse,
        ),
      ),
    );
  });

  test('detecta misma secuencia con identidad diferente', () async {
    await remote.connect('org-test', 'match');
    await remote.publishEvents('org-test', [eventEnvelope(2)]);
    final original = eventEnvelope(2);
    final payload = Map<String, Object?>.from(original.payload)
      ..['sourceEventId'] = 'other-id';
    final checksum = const StableChecksum().of(payload);
    final conflict = SyncEnvelope(
      schemaVersion: original.schemaVersion,
      envelopeId: 'other-envelope',
      matchId: original.matchId,
      sourceDeviceId: original.sourceDeviceId,
      createdAt: original.createdAt,
      payloadType: original.payloadType,
      payload: payload,
      checksum: checksum,
      idempotencyKey: 'other-key',
    );
    await expectLater(
      remote.publishEvents('org-test', [conflict]),
      throwsA(
        isA<RemoteSyncException>().having(
          (error) => error.type,
          'type',
          SyncFailureType.conflict,
        ),
      ),
    );
  });

  test('publica y recupera snapshot versionado', () async {
    final local = await seededLocalFeed();
    final snapshot = (await local.getSnapshot('org-test', 'match'))!;
    final envelope = const SyncEnvelopeFactory().forSnapshot(
      snapshot,
      sourceDeviceId: 'device',
      createdAt: clock.now(),
    );
    await remote.connect('org-test', 'match');
    await remote.publishSnapshot('org-test', envelope);
    expect(await remote.fetchSnapshot('org-test', 'match'), envelope);
  });

  test(
    'watchRemoteFeed emite actualizaciÃ³n a mÃºltiples consumidores',
    () async {
      final first = StreamIterator(remote.watchRemoteFeed('org-test', 'match'));
      final second = StreamIterator(
        remote.watchRemoteFeed('org-test', 'match'),
      );
      expect(await first.moveNext(), isTrue);
      expect(await second.moveNext(), isTrue);
      final firstUpdate = first.moveNext();
      final secondUpdate = second.moveNext();
      await remote.connect('org-test', 'match');
      await remote.publishEvents('org-test', [eventEnvelope(2)]);
      expect(await firstUpdate, isTrue);
      expect(await secondUpdate, isTrue);
      expect(first.current.events, hasLength(1));
      expect(second.current.events, hasLength(1));
      await first.cancel();
      await second.cancel();
    },
  );

  test('closeMatch cierra y rechaza publicaciones posteriores', () async {
    await remote.connect('org-test', 'match');
    await remote.publishEvents('org-test', [eventEnvelope(2)]);
    await remote.closeMatch('org-test', 'match');
    expect(
      (await remote.watchRemoteFeed('org-test', 'match').first).closed,
      isTrue,
    );
    await expectLater(
      remote.publishEvents('org-test', [eventEnvelope(3)]),
      throwsA(
        isA<RemoteSyncException>().having(
          (error) => error.type,
          'type',
          SyncFailureType.remoteClosed,
        ),
      ),
    );
  });

  test('respuestas remotas son copias defensivas', () async {
    await remote.connect('org-test', 'match');
    await remote.publishEvents('org-test', [eventEnvelope(2)]);
    final events = await remote.fetchEventsAfter('org-test', 'match', 0);
    expect(() => events.add(events.first), throwsUnsupportedError);
    expect(() => events.first.payload['new'] = true, throwsUnsupportedError);
    expect(
      (await remote.fetchEventsAfter(
        'org-test',
        'match',
        0,
      )).single.payload['new'],
      isNull,
    );
  });
}
