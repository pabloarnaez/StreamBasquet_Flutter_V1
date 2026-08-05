import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/control_table/domain/exceptions/control_table_exception.dart';
import 'package:stream_basquet/features/control_table/domain/services/clock_source.dart';
import 'package:stream_basquet/features/control_table/domain/services/control_table_service.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation_player.dart';
import 'package:stream_basquet/features/convocations/domain/enums/convocation_status.dart';

class FakeClockSource implements ClockSource {
  FakeClockSource(this.value);

  DateTime value;

  void advance(Duration duration) => value = value.add(duration);

  @override
  DateTime now() => value;
}

void main() {
  late FakeClockSource clock;
  late ControlTableService service;
  late Convocation home;
  late Convocation away;
  late ControlTableSession session;

  setUp(() {
    clock = FakeClockSource(DateTime.utc(2026, 7, 29, 18));
    service = ControlTableService(clock);
    home = _convocation('home-call', 'home', 'roster-home', [
      const ConvocationPlayer(
        membershipId: 'membership-1',
        playerId: 'player-1',
        shirtNumber: 7,
        isCaptain: true,
      ),
    ]);
    away = _convocation('away-call', 'away', 'roster-away', [
      const ConvocationPlayer(
        membershipId: 'membership-2',
        playerId: 'player-2',
        shirtNumber: 12,
      ),
    ]);
    session = _create(service, home, away);
  });

  group('snapshots', () {
    test('crea desde dos convocatorias locked y preserva datos', () {
      expect(session.homeTeam.rosterId, 'roster-home');
      expect(session.homeTeam.players.single.jerseyNumberSnapshot, 7);
      expect(session.homeTeam.players.single.isCaptain, isTrue);
      expect(session.events.single.type, MatchEventType.sessionCreated);
    });

    test('el snapshot no cambia si cambia la lista de la convocatoria', () {
      final sourcePlayers = <ConvocationPlayer>[
        const ConvocationPlayer(
          membershipId: 'membership-live',
          playerId: 'player-live',
          shirtNumber: 5,
        ),
      ];
      final source = _convocation(
        'home-live',
        'home',
        'roster-home',
        sourcePlayers,
      );
      final snapshot = _create(service, source, away);

      sourcePlayers
        ..clear()
        ..add(
          const ConvocationPlayer(
            membershipId: 'membership-new',
            playerId: 'player-new',
            shirtNumber: 99,
          ),
        );

      expect(snapshot.homeTeam.players.single.playerId, 'player-live');
      expect(snapshot.homeTeam.players.single.jerseyNumberSnapshot, 5);
    });

    test('rechaza una convocatoria faltante', () {
      expect(
        () => service.createSession(
          id: 'control-match',
          organizationId: 'org-test',
          matchId: 'match',
          homeTeamId: 'home',
          awayTeamId: 'away',
          homeConvocation: home,
          awayConvocation: null,
          snapshots: const ControlTableSnapshotData(
            teamNames: {},
            playerNames: {},
          ),
        ),
        throwsA(isA<ControlTableException>()),
      );
    });

    for (final status in [
      ConvocationStatus.draft,
      ConvocationStatus.confirmed,
    ]) {
      test('rechaza convocatoria ${status.name}', () {
        expect(
          () => _create(service, home.copyWith(status: status), away),
          throwsA(isA<ControlTableException>()),
        );
      });
    }

    test('impide jugadores duplicados', () {
      final duplicate = _convocation('home-call', 'home', 'roster-home', [
        const ConvocationPlayer(
          membershipId: 'membership-1',
          playerId: 'player-1',
          shirtNumber: 7,
        ),
        const ConvocationPlayer(
          membershipId: 'membership-2',
          playerId: 'player-1',
          shirtNumber: 8,
        ),
      ]);
      expect(
        () => _create(service, duplicate, away),
        throwsA(isA<ControlTableException>()),
      );
    });
  });

  group('marcador y controles', () {
    for (final points in [1, 2, 3]) {
      test('agrega $points puntos', () {
        final result = service.addScore(session, 'home', points);
        expect(result.score.home, points);
        expect(result.events.last.value, points);
      });
    }

    test('corrige marcador y nunca permite negativo', () {
      expect(service.correctScore(session, 'away', 8).score.away, 8);
      expect(
        () => service.correctScore(session, 'away', -1),
        throwsA(isA<ControlTableException>()),
      );
    });

    test('agrega y corrige faltas sin negativos', () {
      expect(service.addTeamFoul(session, 'home').homeTeam.teamFouls, 1);
      expect(
        service.correctTeamFouls(session, 'home', 4).homeTeam.teamFouls,
        4,
      );
      expect(
        () => service.correctTeamFouls(session, 'home', -1),
        throwsA(isA<ControlTableException>()),
      );
    });

    test('usa timeouts hasta cero', () {
      var result = session;
      for (var i = 0; i < 3; i++) {
        result = service.useTimeout(result, 'away');
      }
      expect(result.awayTeam.timeoutsRemaining, 0);
      expect(
        () => service.useTimeout(result, 'away'),
        throwsA(isA<ControlTableException>()),
      );
    });

    test('cambia posesión', () {
      expect(
        service.changePossession(session, PossessionSide.home).possession,
        PossessionSide.home,
      );
    });
  });

  group('reloj y períodos', () {
    test('start, tick, pause y resume son deterministas', () {
      var result = service.startClock(session);
      expect(result.status, ControlTableStatus.running);
      clock.advance(const Duration(seconds: 10));
      result = service.tick(result);
      expect(
        result.clock.remainingDuration,
        const Duration(minutes: 9, seconds: 50),
      );
      result = service.pauseClock(result);
      expect(result.status, ControlTableStatus.paused);
      result = service.startClock(result);
      expect(result.clock.status, GameClockStatus.running);
    });

    test('llega a cero sin valores negativos y finaliza período', () {
      var result = service.startClock(session);
      clock.advance(const Duration(minutes: 11));
      result = service.tick(result);
      expect(result.clock.remainingDuration, Duration.zero);
      expect(result.status, ControlTableStatus.periodEnded);
      expect(result.period.isEnded, isTrue);
    });

    test('finaliza y avanza período', () {
      final ended = service.endPeriod(session);
      final next = service.advancePeriod(ended);
      expect(next.period.current, 2);
      expect(next.clock.remainingDuration, const Duration(minutes: 10));
    });
  });

  group('eventos y undo', () {
    test('mantiene secuencia incremental', () {
      var result = service.addScore(session, 'home', 2);
      result = service.addTeamFoul(result, 'away');
      expect(result.events.map((event) => event.sequence), [1, 2, 3]);
    });

    test('undo restaura puntos, falta, timeout y posesión', () {
      var result = service.addScore(session, 'home', 3);
      result = service.undoLastEvent(result);
      expect(result.score.home, 0);
      result = service.addTeamFoul(result, 'away');
      result = service.undoLastEvent(result);
      expect(result.awayTeam.teamFouls, 0);
      result = service.useTimeout(result, 'home');
      result = service.undoLastEvent(result);
      expect(result.homeTeam.timeoutsRemaining, 3);
      result = service.changePossession(result, PossessionSide.away);
      result = service.undoLastEvent(result);
      expect(result.possession, PossessionSide.none);
      expect(result.events.last.type, MatchEventType.eventUndone);
    });

    test('finished es inmutable y no admite undo', () {
      final finished = service.finishMatch(
        service.addScore(session, 'home', 1),
      );
      expect(finished.finishedAt, isNotNull);
      expect(
        () => service.addScore(finished, 'home', 1),
        throwsA(isA<ControlTableException>()),
      );
      expect(
        () => service.undoLastEvent(finished),
        throwsA(isA<ControlTableException>()),
      );
    });

    test(
      'tick no puede mutar una sesión finished aunque el reloj esté running',
      () {
        final finished = service
            .finishMatch(session)
            .copyWith(
              clock: GameClock(
                initialDuration: const Duration(minutes: 10),
                remainingDuration: const Duration(minutes: 9),
                status: GameClockStatus.running,
                lastStartedAt: clock.now(),
              ),
            );
        clock.advance(const Duration(seconds: 5));

        expect(
          () => service.tick(finished),
          throwsA(isA<ControlTableException>()),
        );
      },
    );

    test('undo no atraviesa una corrección posterior no reversible', () {
      var result = service.addScore(session, 'home', 3);
      result = service.correctScore(result, 'home', 10);

      expect(
        () => service.undoLastEvent(result),
        throwsA(isA<ControlTableException>()),
      );
      expect(result.score.home, 10);
      expect(result.events.last.type, MatchEventType.scoreCorrected);
    });
  });
}

Convocation _convocation(
  String id,
  String teamId,
  String rosterId,
  List<ConvocationPlayer> players,
) {
  final timestamp = DateTime.utc(2026, 7, 29, 17);
  return Convocation(
    id: id,
    organizationId: 'org-test',
    matchId: 'match',
    rosterId: rosterId,
    teamId: teamId,
    status: ConvocationStatus.locked,
    players: players,
    confirmedAt: timestamp,
    lockedAt: timestamp,
  );
}

ControlTableSession _create(
  ControlTableService service,
  Convocation home,
  Convocation away,
) => service.createSession(
  id: 'control-match',
  organizationId: 'org-test',
  matchId: 'match',
  homeTeamId: 'home',
  awayTeamId: 'away',
  homeConvocation: home,
  awayConvocation: away,
  snapshots: const ControlTableSnapshotData(
    teamNames: {'home': 'Local', 'away': 'Visitante'},
    playerNames: {'player-1': 'Ana Uno', 'player-2': 'Beto Dos'},
    personIds: {'player-1': 'person-1', 'player-2': 'person-2'},
  ),
);
