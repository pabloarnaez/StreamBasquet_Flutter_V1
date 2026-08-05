import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/in_memory_connectivity_service.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/in_memory_remote_live_match_data_source.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/sync_outbox_memory_data_source.dart';
import 'package:stream_basquet/features/remote_sync/data/repositories/remote_sync_repository_impl.dart';
import 'package:stream_basquet/features/remote_sync/data/serializers/remote_sync_serializers.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';
import 'package:stream_basquet/features/remote_sync/domain/services/sync_services.dart';

import '../../live_match_events/live_match_test_helper.dart';
import '../remote_sync_test_helper.dart';

void main() {
  late FakeSyncClock clock;
  late InMemoryRemoteLiveMatchDataSource remote;
  late InMemoryConnectivityService connectivity;
  late SyncOutboxMemoryDataSource outbox;
  late SyncConflictMemoryDataSource conflicts;
  late InMemorySyncObservability observability;
  late RemoteSyncRepositoryImpl repository;

  Future<void> createRepository({
    ControlTableStatus status = ControlTableStatus.running,
    List<MatchEvent>? events,
  }) async {
    clock = FakeSyncClock(DateTime.utc(2026, 7, 30, 12));
    remote = InMemoryRemoteLiveMatchDataSource(now: clock.now);
    connectivity = InMemoryConnectivityService();
    outbox = SyncOutboxMemoryDataSource();
    conflicts = SyncConflictMemoryDataSource();
    observability = InMemorySyncObservability();
    repository = RemoteSyncRepositoryImpl(
      organizationId: 'org-test',
      localFeed: await seededLocalFeed(status: status, events: events),
      remote: remote,
      outbox: outbox,
      conflictRepository: conflicts,
      connectivity: connectivity,
      clock: clock,
      observability: observability,
      batchSize: 10,
    );
  }

  test('initialize es idempotente y no sincroniza', () async {
    await createRepository();
    final first = await repository.initialize('org-test', 'match');
    final second = await repository.initialize('org-test', 'match');
    expect(second, first);
    expect(first.status, RemoteSyncStatus.idle);
    expect(
      (await remote.fetchCursor(
        'org-test',
        'match',
      )).lastAcceptedSourceSequence,
      0,
    );
  });

  test('rechaza cualquier operaciÃƒÂ³n solicitada desde otro tenant', () async {
    await createRepository();
    await expectLater(
      repository.initialize('org-other', 'match'),
      throwsStateError,
    );
    expect(
      () => repository.pendingOperations('org-other', 'match'),
      throwsStateError,
    );
  });

  test('synchronize publica proyecciÃ³n y limpia outbox', () async {
    await createRepository();
    final result = await repository.synchronize('org-test', 'match');
    expect(result.status, RemoteSyncStatus.synchronized);
    expect(result.remoteSourceSequence, 2);
    expect(await repository.pendingOperations('org-test', 'match'), isEmpty);
    expect(await remote.fetchEventsAfter('org-test', 'match', 0), hasLength(1));
    expect(await remote.fetchSnapshot('org-test', 'match'), isNotNull);
  });

  test('doble worker comparte operaciÃ³n sin duplicar remoto', () async {
    await createRepository();
    final results = await Future.wait([
      repository.synchronize('org-test', 'match'),
      repository.synchronize('org-test', 'match'),
    ]);
    expect(results[0], results[1]);
    expect(await remote.fetchEventsAfter('org-test', 'match', 0), hasLength(1));
  });

  test('offline conserva outbox lÃ³gica y volver online sincroniza', () async {
    await createRepository();
    connectivity.setState(RemoteConnectionState.offline);
    remote.online = false;
    final offline = await repository.synchronize('org-test', 'match');
    expect(offline.status, RemoteSyncStatus.offline);
    expect(offline.pendingCount, greaterThan(0));
    expect(await outbox.getPending('org-test', 'match'), isNotEmpty);
    remote.online = true;
    connectivity.setState(RemoteConnectionState.online);
    final online = await repository.synchronize('org-test', 'match');
    expect(online.status, RemoteSyncStatus.synchronized);
  });

  test('timeout posterior a acceptance reintenta sin duplicar', () async {
    await createRepository();
    remote.timeoutAfterAcceptance = true;
    final first = await repository.synchronize('org-test', 'match');
    expect(first.status, RemoteSyncStatus.retryScheduled);
    clock.advance(const Duration(seconds: 1));
    final retry = await repository.retryPending('org-test', 'match');
    expect(retry.status, RemoteSyncStatus.synchronized);
    expect(await remote.fetchEventsAfter('org-test', 'match', 0), hasLength(1));
  });

  test('error permanente no se reintenta', () async {
    await createRepository();
    remote.rejectNextEvent = true;
    final result = await repository.synchronize('org-test', 'match');
    expect(result.status, RemoteSyncStatus.error);
    final pending = await repository.pendingOperations('org-test', 'match');
    expect(pending.first.status, SyncOperationStatus.failed);
  });

  test('finished confirma previos, snapshot final y cierra remoto', () async {
    await createRepository(
      status: ControlTableStatus.finished,
      events: [
        matchEvent(1, MatchEventType.sessionCreated),
        matchEvent(2, MatchEventType.scoreAdded),
        matchEvent(3, MatchEventType.matchFinished),
      ],
    );
    final result = await repository.synchronize('org-test', 'match');
    expect(result.status, RemoteSyncStatus.finished);
    final remoteState = await remote.watchRemoteFeed('org-test', 'match').first;
    expect(remoteState.closed, isTrue);
    expect(remoteState.cursor.lastAcceptedSourceSequence, 3);
    expect(await repository.pendingOperations('org-test', 'match'), isEmpty);
  });

  test(
    'reconcile detecta conflicto de historial sin modificar local',
    () async {
      await createRepository();
      await remote.connect('org-test', 'match');
      final original = eventEnvelope(2);
      final alteredPayload = Map<String, Object?>.from(original.payload)
        ..['sourceEventId'] = 'remote-other';
      final altered = SyncEnvelope(
        schemaVersion: original.schemaVersion,
        envelopeId: 'remote-other',
        matchId: 'match',
        sourceDeviceId: 'remote',
        createdAt: clock.now(),
        payloadType: SyncPayloadType.event,
        payload: alteredPayload,
        checksum: const StableChecksum().of(alteredPayload),
        idempotencyKey: 'remote-other',
      );
      await remote.publishEvents('org-test', [altered]);
      final result = await repository.reconcile('org-test', 'match');
      expect(result, SyncReconciliationResult.conflict);
      expect(await repository.conflicts('org-test', 'match'), hasLength(1));
    },
  );

  test('observabilidad registra inicio, ack y recuperaciÃ³n', () async {
    await createRepository();
    await repository.synchronize('org-test', 'match');
    final types = observability.entriesFor('match').map((entry) => entry.type);
    expect(
      types,
      containsAll(['syncStarted', 'batchSent', 'batchAcknowledged']),
    );
  });
}
