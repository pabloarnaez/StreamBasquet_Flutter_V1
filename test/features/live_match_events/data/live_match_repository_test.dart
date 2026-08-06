import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/live_match_events/data/datasources/live_match_memory_data_source.dart';
import 'package:stream_basquet/features/live_match_events/data/repositories/live_match_repository_impl.dart';
import 'package:stream_basquet/features/live_match_events/domain/exceptions/live_match_exception.dart';

import '../live_match_test_helper.dart';

void main() {
  late LiveMatchRepositoryImpl repository;

  setUp(() {
    repository = LiveMatchRepositoryImpl(
      LiveMatchMemoryDataSource(now: () => DateTime.utc(2026, 7, 29, 20)),
    );
  });

  test('secuencia pÃºblica es compacta y estable al omitir internos', () async {
    final feed = await repository.rebuildFeed(
      'org-test',
      liveSession(
        events: [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(2, MatchEventType.clockReset),
          matchEvent(3, MatchEventType.clockStarted),
          matchEvent(4, MatchEventType.scoreAdded, value: 2),
        ],
      ),
    );
    expect(feed.events.map((e) => e.publicSequence), [1, 2]);
    expect(feed.events.map((e) => e.sourceSequence), [3, 4]);
  });

  test('rebuild es idempotente y deduplica identidad fuente', () async {
    final first = await repository.rebuildFeed('org-test', liveSession());
    final second = await repository.rebuildFeed('org-test', liveSession());
    expect(second.events, first.events);
    expect(second.events.map((e) => e.sourceEventId).toSet(), hasLength(1));
  });

  test('getEventsAfter reconcilia por sourceSequence', () async {
    await repository.rebuildFeed(
      'org-test',
      liveSession(
        events: [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(2, MatchEventType.clockStarted),
          matchEvent(3, MatchEventType.scoreAdded, value: 2),
        ],
      ),
    );
    final events = await repository.getEventsAfter('org-test', 'match', 2);
    expect(events, hasLength(1));
    expect(events.single.sourceSequence, 3);
  });

  test('detecta gap en secuencia fuente', () async {
    await expectLater(
      repository.rebuildFeed(
        'org-test',
        liveSession(
          events: [
            matchEvent(1, MatchEventType.sessionCreated),
            matchEvent(3, MatchEventType.scoreAdded),
          ],
        ),
      ),
      throwsA(isA<LiveMatchSequenceGapException>()),
    );
  });

  test('snapshot se obtiene sin consultar roster vivo', () async {
    await repository.rebuildFeed('org-test', liveSession());
    final snapshot = await repository.getSnapshot('org-test', 'match');
    expect(snapshot!.homeTeam.players.single.playerId, 'player-snapshot');
    expect(snapshot.homeTeam.players.single.jerseyNumber, 7);
  });

  test('snapshot, eventos y stream quedan aislados por tenant', () async {
    await repository.rebuildFeed('org-test', liveSession());
    expect(await repository.getSnapshot('org-other', 'match'), isNull);
    expect(await repository.getEventsAfter('org-other', 'match', 0), isEmpty);
    expect(await repository.watchFeed('org-other', 'match').first, isNull);
  });

  test('finished cierra el feed para nuevos eventos', () async {
    final finished = liveSession(
      status: ControlTableStatus.finished,
      events: [
        matchEvent(1, MatchEventType.sessionCreated),
        matchEvent(2, MatchEventType.matchFinished),
      ],
    );
    await repository.rebuildFeed('org-test', finished);
    await expectLater(
      repository.rebuildFeed(
        'org-test',
        liveSession(
          status: ControlTableStatus.finished,
          events: [
            ...finished.events,
            matchEvent(3, MatchEventType.scoreAdded),
          ],
        ),
      ),
      throwsA(isA<LiveMatchException>()),
    );
  });

  test('devuelve copias defensivas de eventos y payload', () async {
    await repository.rebuildFeed(
      'org-test',
      liveSession(
        events: [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(
            2,
            MatchEventType.scoreAdded,
            metadata: {'label': 'original'},
          ),
        ],
      ),
    );
    final events = await repository.getEventsAfter('org-test', 'match', 0);
    expect(() => events.add(events.first), throwsUnsupportedError);
    expect(
      () => events.first.payload['label'] = 'mutado',
      throwsUnsupportedError,
    );
    expect(
      (await repository.getEventsAfter(
        'org-test',
        'match',
        0,
      )).single.payload['label'],
      'original',
    );
  });
}
