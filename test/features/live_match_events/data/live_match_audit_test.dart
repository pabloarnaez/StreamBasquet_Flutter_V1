import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/live_match_events/data/datasources/live_match_memory_data_source.dart';
import 'package:stream_basquet/features/live_match_events/data/repositories/live_match_repository_impl.dart';
import 'package:stream_basquet/features/live_match_events/domain/entities/live_match_models.dart';
import 'package:stream_basquet/features/live_match_events/domain/exceptions/live_match_exception.dart';

import '../live_match_test_helper.dart';

void main() {
  late LiveMatchRepositoryImpl repository;

  setUp(() {
    repository = LiveMatchRepositoryImpl(LiveMatchMemoryDataSource());
  });

  test('ready se publica paused y running se publica live', () async {
    final ready = await repository.rebuildFeed(
      'org-test',
      liveSession(status: ControlTableStatus.ready),
    );
    expect(ready.status, LiveMatchFeedStatus.paused);

    final running = await repository.rebuildFeed('org-test', liveSession());
    expect(running.status, LiveMatchFeedStatus.live);
  });

  test('rechaza mismo sourceEventId con secuencias diferentes', () async {
    final duplicateId = MatchEvent(
      organizationId: 'org-test',
      id: 'source-1',
      matchId: 'match',
      sequence: 2,
      type: MatchEventType.scoreAdded,
      period: 1,
      gameClockRemaining: const Duration(minutes: 8),
      occurredAt: DateTime.utc(2026, 7, 29, 18, 2),
      reversible: false,
    );
    await expectLater(
      repository.rebuildFeed(
        'org-test',
        liveSession(
          events: [matchEvent(1, MatchEventType.sessionCreated), duplicateId],
        ),
      ),
      throwsA(isA<LiveMatchDuplicateSourceException>()),
    );
  });

  test(
    'rechaza secuencia duplicada, inicial inesperada y fuera de orden',
    () async {
      for (final events in [
        [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(1, MatchEventType.scoreAdded),
        ],
        [matchEvent(2, MatchEventType.sessionCreated)],
        [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(3, MatchEventType.scoreAdded),
          matchEvent(2, MatchEventType.clockStarted),
        ],
      ]) {
        await expectLater(
          repository.rebuildFeed('org-test', liveSession(events: events)),
          throwsA(isA<LiveMatchSequenceGapException>()),
        );
      }
    },
  );

  test(
    'gap no corrompe el feed y rebuild vÃ¡lido recupera consistencia',
    () async {
      final original = await repository.rebuildFeed('org-test', liveSession());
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
      expect(
        await repository.getSnapshot('org-test', 'match'),
        original.snapshot,
      );

      final recovered = await repository.rebuildFeed(
        'org-test',
        liveSession(
          events: [
            matchEvent(1, MatchEventType.sessionCreated),
            matchEvent(2, MatchEventType.clockReset),
            matchEvent(3, MatchEventType.scoreAdded),
          ],
        ),
      );
      expect(recovered.events.single.sourceSequence, 3);
      expect(recovered.events.single.publicSequence, 1);
    },
  );

  test('payload anidado queda congelado y sin aliasing', () async {
    final nested = <String, Object?>{
      'details': <String, Object?>{
        'labels': <Object?>['original'],
      },
    };
    await repository.rebuildFeed(
      'org-test',
      liveSession(
        events: [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(2, MatchEventType.scoreAdded, metadata: nested),
        ],
      ),
    );
    (nested['details']! as Map<String, Object?>)['labels'] = ['changed'];
    final payload =
        (await repository.getEventsAfter(
          'org-test',
          'match',
          0,
        )).single.payload;
    final details = payload['details']! as Map<String, Object?>;
    final labels = details['labels']! as List<Object?>;
    expect(labels, ['original']);
    expect(() => labels.add('mutated'), throwsUnsupportedError);
    expect(() => details['new'] = true, throwsUnsupportedError);
  });

  test('getEventsAfter usa sourceSequence en todos los bordes', () async {
    await repository.rebuildFeed(
      'org-test',
      liveSession(
        events: [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(2, MatchEventType.clockReset),
          matchEvent(3, MatchEventType.scoreAdded),
          matchEvent(4, MatchEventType.scoreCorrected),
          matchEvent(5, MatchEventType.eventUndone),
          matchEvent(6, MatchEventType.matchFinished),
        ],
        status: ControlTableStatus.finished,
      ),
    );
    expect(
      await repository.getEventsAfter('org-test', 'match', 0),
      hasLength(4),
    );
    expect(
      await repository.getEventsAfter('org-test', 'match', 3),
      hasLength(3),
    );
    expect(await repository.getEventsAfter('org-test', 'match', 6), isEmpty);
    expect(await repository.getEventsAfter('org-test', 'match', 99), isEmpty);
  });

  test(
    'rebuild no puede alterar snapshot finalizado con igual secuencia',
    () async {
      final finished = await repository.rebuildFeed(
        'org-test',
        liveSession(
          status: ControlTableStatus.finished,
          events: [
            matchEvent(1, MatchEventType.sessionCreated),
            matchEvent(2, MatchEventType.matchFinished),
          ],
        ),
      );
      final tampered = liveSession(
        status: ControlTableStatus.finished,
        events: [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(2, MatchEventType.matchFinished),
        ],
      ).copyWith(score: const ScoreState(home: 99, away: 99));
      final rebuilt = await repository.rebuildFeed('org-test', tampered);
      expect(rebuilt, finished);
      expect(rebuilt.snapshot.scoreboard.homeScore, 2);
    },
  );

  test(
    'watchFeed soporta mÃºltiples suscriptores sin aliasing ni duplicados',
    () async {
      final first = StreamIterator(repository.watchFeed('org-test', 'match'));
      final second = StreamIterator(repository.watchFeed('org-test', 'match'));
      expect(await first.moveNext(), isTrue);
      expect(await second.moveNext(), isTrue);
      expect(first.current, isNull);
      expect(second.current, isNull);
      final firstUpdate = first.moveNext();
      final secondUpdate = second.moveNext();
      final rebuilt = await repository.rebuildFeed('org-test', liveSession());
      expect(await firstUpdate, isTrue);
      expect(await secondUpdate, isTrue);
      expect(first.current, rebuilt);
      expect(second.current, rebuilt);
      expect(first.current!.events, hasLength(1));
      expect(second.current!.events, hasLength(1));
      await first.cancel();
      await second.cancel();
    },
  );

  test('IDs vacÃ­os se rechazan en todos los accesos pÃºblicos', () async {
    await expectLater(
      repository.getSnapshot('org-test', ' '),
      throwsA(isA<LiveMatchException>()),
    );
    await expectLater(
      repository.getEventsAfter('org-test', '', 0),
      throwsA(isA<LiveMatchException>()),
    );
    expect(
      () => repository.watchFeed('org-test', ''),
      throwsA(isA<LiveMatchException>()),
    );
  });
}
