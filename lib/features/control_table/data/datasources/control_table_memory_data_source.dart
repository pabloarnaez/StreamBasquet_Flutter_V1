import 'dart:async';

import '../../domain/entities/control_table_models.dart';
import '../../domain/exceptions/control_table_exception.dart';

class ControlTableMemoryDataSource {
  final Map<String, ControlTableSession> _sessions = {};
  final Map<String, StreamController<ControlTableSession?>> _controllers = {};

  Future<ControlTableSession?> getByMatchId(String matchId) async {
    final session = _sessions[matchId];
    return session == null ? null : _copySession(session);
  }

  Future<ControlTableSession> createOrGet(ControlTableSession session) async {
    final existing = _sessions[session.matchId];
    if (existing != null) return _copySession(existing);
    final stored = _copySession(session);
    _sessions[session.matchId] = stored;
    _controller(session.matchId).add(_copySession(stored));
    return _copySession(stored);
  }

  Future<ControlTableSession> save(ControlTableSession session) async {
    final current = _sessions[session.matchId];
    if (current == null) {
      throw const ControlTableException('La sesión no existe.');
    }
    if (current.isFinished) {
      throw const ControlTableException('La mesa finalizada es inmutable.');
    }
    final stored = _copySession(session);
    _sessions[session.matchId] = stored;
    _controller(session.matchId).add(_copySession(stored));
    return _copySession(stored);
  }

  Stream<ControlTableSession?> watchByMatchId(String matchId) async* {
    final current = _sessions[matchId];
    yield current == null ? null : _copySession(current);
    yield* _controller(matchId).stream;
  }

  StreamController<ControlTableSession?> _controller(String matchId) =>
      _controllers.putIfAbsent(
        matchId,
        () => StreamController<ControlTableSession?>.broadcast(),
      );

  ControlTableSession _copySession(ControlTableSession source) {
    ControlTableTeam copyTeam(ControlTableTeam team) => ControlTableTeam(
      teamId: team.teamId,
      rosterId: team.rosterId,
      convocationId: team.convocationId,
      teamNameSnapshot: team.teamNameSnapshot,
      players: List.unmodifiable(
        team.players.map(
          (player) => ControlTablePlayer(
            playerId: player.playerId,
            personId: player.personId,
            displayNameSnapshot: player.displayNameSnapshot,
            jerseyNumberSnapshot: player.jerseyNumberSnapshot,
            isCaptain: player.isCaptain,
          ),
        ),
      ),
      teamFouls: team.teamFouls,
      timeoutsRemaining: team.timeoutsRemaining,
    );

    return ControlTableSession(
      id: source.id,
      matchId: source.matchId,
      status: source.status,
      homeTeam: copyTeam(source.homeTeam),
      awayTeam: copyTeam(source.awayTeam),
      score: ScoreState(home: source.score.home, away: source.score.away),
      clock: GameClock(
        initialDuration: source.clock.initialDuration,
        remainingDuration: source.clock.remainingDuration,
        status: source.clock.status,
        lastStartedAt: source.clock.lastStartedAt,
      ),
      period: GamePeriod(
        current: source.period.current,
        maximumRegulationPeriods: source.period.maximumRegulationPeriods,
        isEnded: source.period.isEnded,
      ),
      possession: source.possession,
      events:
          source.events
              .map(
                (event) => MatchEvent(
                  id: event.id,
                  matchId: event.matchId,
                  sequence: event.sequence,
                  type: event.type,
                  teamId: event.teamId,
                  playerId: event.playerId,
                  value: event.value,
                  period: event.period,
                  gameClockRemaining: event.gameClockRemaining,
                  occurredAt: event.occurredAt,
                  metadata: Map.unmodifiable(event.metadata),
                  reversible: event.reversible,
                ),
              )
              .toList(),
      createdAt: source.createdAt,
      updatedAt: source.updatedAt,
      finishedAt: source.finishedAt,
    );
  }
}
