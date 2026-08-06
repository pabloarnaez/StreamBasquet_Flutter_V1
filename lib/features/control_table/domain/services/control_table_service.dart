import '../../../convocations/domain/entities/convocation.dart';
import '../../../convocations/domain/enums/convocation_status.dart';
import '../entities/control_table_models.dart';
import '../exceptions/control_table_exception.dart';
import 'clock_source.dart';

class ControlTableSnapshotData {
  const ControlTableSnapshotData({
    required this.teamNames,
    required this.playerNames,
    this.personIds = const {},
  });

  final Map<String, String> teamNames;
  final Map<String, String> playerNames;
  final Map<String, String> personIds;
}

class ControlTableService {
  const ControlTableService(this.clockSource);

  final ClockSource clockSource;

  ControlTableSession createSession({
    required String id,
    required String organizationId,
    required String matchId,
    required String homeTeamId,
    required String awayTeamId,
    required Convocation? homeConvocation,
    required Convocation? awayConvocation,
    required ControlTableSnapshotData snapshots,
  }) {
    if (homeConvocation == null || awayConvocation == null) {
      throw const ControlTableException(
        'Se requieren las dos convocatorias bloqueadas.',
      );
    }
    _validateConvocation(homeConvocation, matchId, homeTeamId);
    _validateConvocation(awayConvocation, matchId, awayTeamId);
    if (homeConvocation.teamId == awayConvocation.teamId) {
      throw const ControlTableException(
        'Las convocatorias deben pertenecer a equipos diferentes.',
      );
    }
    final now = clockSource.now();
    final home = _snapshotTeam(homeConvocation, snapshots);
    final away = _snapshotTeam(awayConvocation, snapshots);
    final clock = GameClock.regulation();
    final created = MatchEvent(
      organizationId: organizationId,
      id: '$id-event-1',
      matchId: matchId,
      sequence: 1,
      type: MatchEventType.sessionCreated,
      period: 1,
      gameClockRemaining: clock.remainingDuration,
      occurredAt: now,
      reversible: false,
    );
    return ControlTableSession(
      id: id,
      organizationId: organizationId,
      matchId: matchId,
      status: ControlTableStatus.ready,
      homeTeam: home,
      awayTeam: away,
      score: const ScoreState(),
      clock: clock,
      period: const GamePeriod(),
      possession: PossessionSide.none,
      events: [created],
      createdAt: now,
      updatedAt: now,
    );
  }

  ControlTableSession startClock(ControlTableSession session) {
    _ensureMutable(session);
    if (session.period.isEnded) {
      throw const ControlTableException('El período ya terminó.');
    }
    if (session.clock.status == GameClockStatus.running) return session;
    final now = clockSource.now();
    final isResume = session.clock.status == GameClockStatus.paused;
    final clock = session.clock.copyWith(
      status: GameClockStatus.running,
      lastStartedAt: now,
    );
    return _withEvent(
      session.copyWith(status: ControlTableStatus.running, clock: clock),
      isResume ? MatchEventType.clockResumed : MatchEventType.clockStarted,
      now,
    );
  }

  ControlTableSession tick(ControlTableSession session) {
    _ensureMutable(session);
    if (session.clock.status != GameClockStatus.running) return session;
    final now = clockSource.now();
    final startedAt = session.clock.lastStartedAt;
    if (startedAt == null) return session;
    final elapsed = now.difference(startedAt);
    final remaining = session.clock.remainingDuration - elapsed;
    if (remaining <= Duration.zero) {
      return _withEvent(
        session.copyWith(
          status: ControlTableStatus.periodEnded,
          clock: session.clock.copyWith(
            remainingDuration: Duration.zero,
            status: GameClockStatus.ended,
            clearLastStartedAt: true,
          ),
          period: GamePeriod(
            current: session.period.current,
            maximumRegulationPeriods: session.period.maximumRegulationPeriods,
            isEnded: true,
          ),
        ),
        MatchEventType.periodEnded,
        now,
      );
    }
    return session.copyWith(
      clock: session.clock.copyWith(
        remainingDuration: remaining,
        lastStartedAt: now,
      ),
      updatedAt: now,
    );
  }

  ControlTableSession pauseClock(ControlTableSession session) {
    _ensureMutable(session);
    final ticked = tick(session);
    if (ticked.clock.status != GameClockStatus.running) return ticked;
    final now = clockSource.now();
    return _withEvent(
      ticked.copyWith(
        status: ControlTableStatus.paused,
        clock: ticked.clock.copyWith(
          status: GameClockStatus.paused,
          clearLastStartedAt: true,
        ),
      ),
      MatchEventType.clockPaused,
      now,
    );
  }

  ControlTableSession addScore(
    ControlTableSession session,
    String teamId,
    int points,
  ) {
    _ensureMutable(session);
    if (points < 1 || points > 3) {
      throw const ControlTableException('Los puntos deben ser 1, 2 o 3.');
    }
    final isHome = _isHome(session, teamId);
    final score = ScoreState(
      home: session.score.home + (isHome ? points : 0),
      away: session.score.away + (isHome ? 0 : points),
    );
    return _withEvent(
      session.copyWith(score: score),
      MatchEventType.scoreAdded,
      clockSource.now(),
      teamId: teamId,
      value: points,
      reversible: true,
      metadata: {'previous': isHome ? session.score.home : session.score.away},
    );
  }

  ControlTableSession correctScore(
    ControlTableSession session,
    String teamId,
    int value,
  ) {
    _ensureMutable(session);
    if (value < 0) {
      throw const ControlTableException('El marcador no puede ser negativo.');
    }
    final isHome = _isHome(session, teamId);
    return _withEvent(
      session.copyWith(
        score: ScoreState(
          home: isHome ? value : session.score.home,
          away: isHome ? session.score.away : value,
        ),
      ),
      MatchEventType.scoreCorrected,
      clockSource.now(),
      teamId: teamId,
      value: value,
    );
  }

  ControlTableSession addTeamFoul(ControlTableSession session, String teamId) {
    _ensureMutable(session);
    final isHome = _isHome(session, teamId);
    final team = isHome ? session.homeTeam : session.awayTeam;
    return _withEvent(
      session.copyWith(
        homeTeam: isHome ? team.copyWith(teamFouls: team.teamFouls + 1) : null,
        awayTeam: isHome ? null : team.copyWith(teamFouls: team.teamFouls + 1),
      ),
      MatchEventType.teamFoulAdded,
      clockSource.now(),
      teamId: teamId,
      value: 1,
      reversible: true,
    );
  }

  ControlTableSession correctTeamFouls(
    ControlTableSession session,
    String teamId,
    int value,
  ) {
    _ensureMutable(session);
    if (value < 0) {
      throw const ControlTableException('Las faltas no pueden ser negativas.');
    }
    final isHome = _isHome(session, teamId);
    return _withEvent(
      session.copyWith(
        homeTeam: isHome ? session.homeTeam.copyWith(teamFouls: value) : null,
        awayTeam: isHome ? null : session.awayTeam.copyWith(teamFouls: value),
      ),
      MatchEventType.teamFoulCorrected,
      clockSource.now(),
      teamId: teamId,
      value: value,
    );
  }

  ControlTableSession useTimeout(ControlTableSession session, String teamId) {
    _ensureMutable(session);
    final isHome = _isHome(session, teamId);
    final team = isHome ? session.homeTeam : session.awayTeam;
    if (team.timeoutsRemaining == 0) {
      throw const ControlTableException('No quedan tiempos muertos.');
    }
    return _withEvent(
      session.copyWith(
        homeTeam:
            isHome
                ? team.copyWith(timeoutsRemaining: team.timeoutsRemaining - 1)
                : null,
        awayTeam:
            isHome
                ? null
                : team.copyWith(timeoutsRemaining: team.timeoutsRemaining - 1),
      ),
      MatchEventType.timeoutUsed,
      clockSource.now(),
      teamId: teamId,
      value: 1,
      reversible: true,
    );
  }

  ControlTableSession changePossession(
    ControlTableSession session,
    PossessionSide side,
  ) {
    _ensureMutable(session);
    return _withEvent(
      session.copyWith(possession: side),
      MatchEventType.possessionChanged,
      clockSource.now(),
      reversible: true,
      metadata: {'previous': session.possession.name, 'next': side.name},
    );
  }

  ControlTableSession endPeriod(ControlTableSession session) {
    _ensureMutable(session);
    final now = clockSource.now();
    final ticked = tick(session);
    if (ticked.period.isEnded) return ticked;
    return _withEvent(
      ticked.copyWith(
        status: ControlTableStatus.periodEnded,
        period: GamePeriod(
          current: session.period.current,
          maximumRegulationPeriods: session.period.maximumRegulationPeriods,
          isEnded: true,
        ),
        clock: ticked.clock.copyWith(
          status: GameClockStatus.ended,
          clearLastStartedAt: true,
        ),
      ),
      MatchEventType.periodEnded,
      now,
    );
  }

  ControlTableSession advancePeriod(ControlTableSession session) {
    _ensureMutable(session);
    if (!session.period.isEnded) {
      throw const ControlTableException('Primero debe finalizar el período.');
    }
    final next = session.period.current + 1;
    final now = clockSource.now();
    return _withEvent(
      session.copyWith(
        status: ControlTableStatus.ready,
        period: GamePeriod(
          current: next,
          maximumRegulationPeriods: session.period.maximumRegulationPeriods,
        ),
        clock: GameClock.regulation(duration: session.clock.initialDuration),
        homeTeam: session.homeTeam.copyWith(teamFouls: 0),
        awayTeam: session.awayTeam.copyWith(teamFouls: 0),
      ),
      MatchEventType.periodAdvanced,
      now,
      value: next,
    );
  }

  ControlTableSession resetClock(ControlTableSession session) {
    _ensureMutable(session);
    return _withEvent(
      session.copyWith(
        status: ControlTableStatus.ready,
        clock: GameClock.regulation(duration: session.clock.initialDuration),
      ),
      MatchEventType.clockReset,
      clockSource.now(),
    );
  }

  ControlTableSession undoLastEvent(ControlTableSession session) {
    _ensureMutable(session);
    if (session.events.isEmpty || !session.events.last.reversible) {
      throw const ControlTableException(
        'El último evento no se puede deshacer de forma segura.',
      );
    }
    final target = session.events.last;
    var restored = session;
    switch (target.type) {
      case MatchEventType.scoreAdded:
        final isHome = _isHome(session, target.teamId!);
        restored = session.copyWith(
          score: ScoreState(
            home:
                isHome
                    ? session.score.home - target.value!
                    : session.score.home,
            away:
                isHome
                    ? session.score.away
                    : session.score.away - target.value!,
          ),
        );
      case MatchEventType.teamFoulAdded:
        final isHome = _isHome(session, target.teamId!);
        restored = session.copyWith(
          homeTeam:
              isHome
                  ? session.homeTeam.copyWith(
                    teamFouls: session.homeTeam.teamFouls - 1,
                  )
                  : null,
          awayTeam:
              isHome
                  ? null
                  : session.awayTeam.copyWith(
                    teamFouls: session.awayTeam.teamFouls - 1,
                  ),
        );
      case MatchEventType.timeoutUsed:
        final isHome = _isHome(session, target.teamId!);
        restored = session.copyWith(
          homeTeam:
              isHome
                  ? session.homeTeam.copyWith(
                    timeoutsRemaining: session.homeTeam.timeoutsRemaining + 1,
                  )
                  : null,
          awayTeam:
              isHome
                  ? null
                  : session.awayTeam.copyWith(
                    timeoutsRemaining: session.awayTeam.timeoutsRemaining + 1,
                  ),
        );
      case MatchEventType.possessionChanged:
        restored = session.copyWith(
          possession: PossessionSide.values.byName(
            target.metadata['previous']! as String,
          ),
        );
      default:
        throw const ControlTableException('El evento no se puede deshacer.');
    }
    return _withEvent(
      restored,
      MatchEventType.eventUndone,
      clockSource.now(),
      metadata: {'eventId': target.id, 'sequence': target.sequence},
    );
  }

  ControlTableSession finishMatch(ControlTableSession session) {
    _ensureMutable(session);
    final now = clockSource.now();
    return _withEvent(
      session.copyWith(
        status: ControlTableStatus.finished,
        clock: session.clock.copyWith(
          status: GameClockStatus.finished,
          clearLastStartedAt: true,
        ),
        finishedAt: now,
      ),
      MatchEventType.matchFinished,
      now,
    );
  }

  void _validateConvocation(
    Convocation convocation,
    String matchId,
    String teamId,
  ) {
    if (convocation.matchId != matchId || convocation.teamId != teamId) {
      throw const ControlTableException(
        'La convocatoria no corresponde al partido y equipo.',
      );
    }
    if (convocation.status != ConvocationStatus.locked ||
        convocation.confirmedAt == null ||
        convocation.lockedAt == null) {
      throw const ControlTableException(
        'La convocatoria debe estar bloqueada y confirmada.',
      );
    }
    final selected = convocation.players.where((player) => player.selected);
    if (selected.map((player) => player.playerId).toSet().length !=
        selected.length) {
      throw const ControlTableException('Hay jugadores duplicados.');
    }
    if (selected.where((player) => player.isCaptain).length > 1) {
      throw const ControlTableException('Solo puede existir un capitán.');
    }
  }

  ControlTableTeam _snapshotTeam(
    Convocation convocation,
    ControlTableSnapshotData snapshots,
  ) => ControlTableTeam(
    organizationId: convocation.organizationId,
    teamId: convocation.teamId,
    rosterId: convocation.rosterId,
    convocationId: convocation.id,
    teamNameSnapshot:
        snapshots.teamNames[convocation.teamId] ??
        'Equipo ${convocation.teamId}',
    players: List.unmodifiable(
      convocation.players
          .where((player) => player.selected)
          .map(
            (player) => ControlTablePlayer(
              organizationId: convocation.organizationId,
              playerId: player.playerId,
              personId: snapshots.personIds[player.playerId],
              displayNameSnapshot:
                  snapshots.playerNames[player.playerId] ??
                  'Jugador ${player.playerId}',
              jerseyNumberSnapshot: player.shirtNumber,
              isCaptain: player.isCaptain,
            ),
          ),
    ),
  );

  bool _isHome(ControlTableSession session, String teamId) {
    if (teamId == session.homeTeam.teamId) return true;
    if (teamId == session.awayTeam.teamId) return false;
    throw const ControlTableException('Equipo ajeno a la sesión.');
  }

  void _ensureMutable(ControlTableSession session) {
    if (session.isFinished) {
      throw const ControlTableException('La mesa finalizada es inmutable.');
    }
  }

  ControlTableSession _withEvent(
    ControlTableSession session,
    MatchEventType type,
    DateTime now, {
    String? teamId,
    int? value,
    bool reversible = false,
    Map<String, Object?> metadata = const {},
  }) {
    final sequence = session.events.length + 1;
    final event = MatchEvent(
      organizationId: session.organizationId,
      id: '${session.id}-event-$sequence',
      matchId: session.matchId,
      sequence: sequence,
      type: type,
      teamId: teamId,
      value: value,
      period: session.period.current,
      gameClockRemaining: session.clock.remainingDuration,
      occurredAt: now,
      metadata: metadata,
      reversible: reversible,
    );
    return session.copyWith(events: [...session.events, event], updatedAt: now);
  }
}
