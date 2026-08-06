import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/data/datasources/control_table_memory_data_source.dart';
import 'package:stream_basquet/features/control_table/data/repositories/control_table_repository_impl.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/control_table/domain/exceptions/control_table_exception.dart';

void main() {
  test('createOrGet crea, recupera y no duplica por partido', () async {
    final repository = ControlTableRepositoryImpl(
      ControlTableMemoryDataSource(),
    );
    final first = _session('first');
    final second = _session('second');

    expect(await repository.createOrGet('org-test', first), first);
    expect(await repository.createOrGet('org-test', second), first);
    expect(await repository.getByMatchId('org-test', 'match'), first);
  });

  test('save publica el estado reactivo', () async {
    final repository = ControlTableRepositoryImpl(
      ControlTableMemoryDataSource(),
    );
    final session = await repository.createOrGet('org-test', _session('first'));
    final expectation = expectLater(
      repository.watchByMatchId('org-test', 'match'),
      emitsInOrder([
        session,
        predicate<ControlTableSession>((value) => value.score.home == 2),
      ]),
    );
    await Future<void>.delayed(Duration.zero);
    await repository.save(
      'org-test',
      session.copyWith(score: const ScoreState(home: 2)),
    );
    await expectation;
  });

  test('repository impide sobrescribir una sesiÃ³n finished', () async {
    final repository = ControlTableRepositoryImpl(
      ControlTableMemoryDataSource(),
    );
    final session = await repository.createOrGet('org-test', _session('first'));
    final finished = session.copyWith(
      status: ControlTableStatus.finished,
      finishedAt: DateTime.utc(2026, 7, 29, 20),
    );
    await repository.save('org-test', finished);

    await expectLater(
      repository.save(
        'org-test',
        finished.copyWith(score: const ScoreState(home: 99)),
      ),
      throwsA(isA<ControlTableException>()),
    );
    expect((await repository.getByMatchId('org-test', 'match'))!.score.home, 0);
  });

  test('repository usa copias defensivas de listas y metadata', () async {
    final repository = ControlTableRepositoryImpl(
      ControlTableMemoryDataSource(),
    );
    final sourcePlayers = <ControlTablePlayer>[
      ControlTablePlayer(
        organizationId: 'org-test',
        playerId: 'player-1',
        displayNameSnapshot: 'Jugador uno',
        jerseyNumberSnapshot: 7,
        isCaptain: false,
      ),
    ];
    final sourceMetadata = <String, Object?>{'source': 'original'};
    final sourceEvents = <MatchEvent>[
      MatchEvent(
        organizationId: 'org-test',
        id: 'event-1',
        matchId: 'alias-match',
        sequence: 1,
        type: MatchEventType.sessionCreated,
        period: 1,
        gameClockRemaining: const Duration(minutes: 10),
        occurredAt: DateTime.utc(2026, 7, 29),
        metadata: sourceMetadata,
        reversible: false,
      ),
    ];
    final source = _session('alias').copyWith(
      homeTeam: ControlTableTeam(
        organizationId: 'org-test',
        teamId: 'home',
        rosterId: 'roster-home',
        convocationId: 'call-home',
        teamNameSnapshot: 'Local',
        players: sourcePlayers,
      ),
      events: sourceEvents,
    );
    final aliasSession = ControlTableSession(
      id: source.id,
      organizationId: 'org-test',
      matchId: 'alias-match',
      status: source.status,
      homeTeam: source.homeTeam,
      awayTeam: source.awayTeam,
      score: source.score,
      clock: source.clock,
      period: source.period,
      possession: source.possession,
      events: sourceEvents,
      createdAt: source.createdAt,
      updatedAt: source.updatedAt,
    );

    await repository.createOrGet('org-test', aliasSession);
    sourcePlayers.clear();
    sourceMetadata['source'] = 'mutated';
    sourceEvents.clear();

    final stored = await repository.getByMatchId('org-test', 'alias-match');
    expect(stored!.homeTeam.players, hasLength(1));
    expect(stored.events, hasLength(1));
    expect(stored.events.single.metadata['source'], 'original');
    expect(
      () => stored.homeTeam.players.add(
        ControlTablePlayer(
          organizationId: 'org-test',
          playerId: 'other',
          displayNameSnapshot: 'Otro',
          jerseyNumberSnapshot: 8,
          isCaptain: false,
        ),
      ),
      throwsUnsupportedError,
    );
    expect(
      () => stored.events.single.metadata['source'] = 'external',
      throwsUnsupportedError,
    );
  });

  test('mismo matchId queda aislado por tenant', () async {
    final repository = ControlTableRepositoryImpl(
      ControlTableMemoryDataSource(),
    );
    await repository.createOrGet('org-test', _session('shared'));
    expect(await repository.getByMatchId('org-other', 'match'), isNull);
    expect(await repository.watchByMatchId('org-other', 'match').first, isNull);
  });
}

ControlTableSession _session(String id) {
  final now = DateTime.utc(2026, 7, 29);
  final home = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'home',
    rosterId: 'roster-home',
    convocationId: 'call-home',
    teamNameSnapshot: 'Local',
    players: [],
  );
  final away = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'away',
    rosterId: 'roster-away',
    convocationId: 'call-away',
    teamNameSnapshot: 'Visitante',
    players: [],
  );
  return ControlTableSession(
    id: id,
    organizationId: 'org-test',
    matchId: 'match',
    status: ControlTableStatus.ready,
    homeTeam: home,
    awayTeam: away,
    score: const ScoreState(),
    clock: GameClock.regulation(),
    period: const GamePeriod(),
    possession: PossessionSide.none,
    events: const [],
    createdAt: now,
    updatedAt: now,
  );
}
