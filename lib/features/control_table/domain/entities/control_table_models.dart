import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

enum ControlTableStatus { ready, running, paused, periodEnded, finished }

enum GameClockStatus { ready, running, paused, ended, finished }

enum PossessionSide { none, home, away }

enum MatchEventType {
  sessionCreated,
  clockStarted,
  clockPaused,
  clockResumed,
  scoreAdded,
  scoreCorrected,
  teamFoulAdded,
  teamFoulCorrected,
  timeoutUsed,
  possessionChanged,
  periodStarted,
  periodEnded,
  periodAdvanced,
  clockReset,
  eventUndone,
  matchFinished,
}

class ControlTablePlayer extends Equatable {
  ControlTablePlayer({
    required String organizationId,
    required this.playerId,
    required this.displayNameSnapshot,
    required this.jerseyNumberSnapshot,
    required this.isCaptain,
    this.personId,
  }) : organizationId = requireOrganizationId(organizationId);

  final String organizationId;
  final String playerId;
  final String? personId;
  final String displayNameSnapshot;
  final int? jerseyNumberSnapshot;
  final bool isCaptain;

  @override
  List<Object?> get props => [
    organizationId,
    playerId,
    personId,
    displayNameSnapshot,
    jerseyNumberSnapshot,
    isCaptain,
  ];
}

class ControlTableTeam extends Equatable {
  ControlTableTeam({
    required String organizationId,
    required this.teamId,
    required this.rosterId,
    required this.convocationId,
    required this.teamNameSnapshot,
    required this.players,
    this.teamFouls = 0,
    this.timeoutsRemaining = 3,
  }) : organizationId = requireOrganizationId(organizationId) {
    if (players.any((player) => player.organizationId != organizationId)) {
      throw const TenantMismatch();
    }
  }

  final String organizationId;
  final String teamId;
  final String rosterId;
  final String convocationId;
  final String teamNameSnapshot;
  final List<ControlTablePlayer> players;
  final int teamFouls;
  final int timeoutsRemaining;

  ControlTableTeam copyWith({int? teamFouls, int? timeoutsRemaining}) =>
      ControlTableTeam(
        organizationId: organizationId,
        teamId: teamId,
        rosterId: rosterId,
        convocationId: convocationId,
        teamNameSnapshot: teamNameSnapshot,
        players: List.unmodifiable(players),
        teamFouls: teamFouls ?? this.teamFouls,
        timeoutsRemaining: timeoutsRemaining ?? this.timeoutsRemaining,
      );

  @override
  List<Object?> get props => [
    organizationId,
    teamId,
    rosterId,
    convocationId,
    teamNameSnapshot,
    players,
    teamFouls,
    timeoutsRemaining,
  ];
}

class ScoreState extends Equatable {
  const ScoreState({this.home = 0, this.away = 0});

  final int home;
  final int away;

  @override
  List<Object> get props => [home, away];
}

class GamePeriod extends Equatable {
  const GamePeriod({
    this.current = 1,
    this.maximumRegulationPeriods = 4,
    this.isEnded = false,
  });

  final int current;
  final int maximumRegulationPeriods;
  final bool isEnded;

  @override
  List<Object> get props => [current, maximumRegulationPeriods, isEnded];
}

class GameClock extends Equatable {
  const GameClock({
    required this.initialDuration,
    required this.remainingDuration,
    this.status = GameClockStatus.ready,
    this.lastStartedAt,
  });

  factory GameClock.regulation({
    Duration duration = const Duration(minutes: 10),
  }) => GameClock(initialDuration: duration, remainingDuration: duration);

  final Duration initialDuration;
  final Duration remainingDuration;
  final GameClockStatus status;
  final DateTime? lastStartedAt;

  GameClock copyWith({
    Duration? remainingDuration,
    GameClockStatus? status,
    DateTime? lastStartedAt,
    bool clearLastStartedAt = false,
  }) => GameClock(
    initialDuration: initialDuration,
    remainingDuration: remainingDuration ?? this.remainingDuration,
    status: status ?? this.status,
    lastStartedAt:
        clearLastStartedAt ? null : lastStartedAt ?? this.lastStartedAt,
  );

  @override
  List<Object?> get props => [
    initialDuration,
    remainingDuration,
    status,
    lastStartedAt,
  ];
}

class MatchEvent extends Equatable {
  MatchEvent({
    required String organizationId,
    required this.id,
    required this.matchId,
    required this.sequence,
    required this.type,
    required this.period,
    required this.gameClockRemaining,
    required this.occurredAt,
    required this.reversible,
    this.teamId,
    this.playerId,
    this.value,
    this.metadata = const {},
  }) : organizationId = requireOrganizationId(organizationId);

  final String organizationId;
  final String id;
  final String matchId;
  final int sequence;
  final MatchEventType type;
  final String? teamId;
  final String? playerId;
  final int? value;
  final int period;
  final Duration gameClockRemaining;
  final DateTime occurredAt;
  final Map<String, Object?> metadata;
  final bool reversible;

  @override
  List<Object?> get props => [
    organizationId,
    id,
    matchId,
    sequence,
    type,
    teamId,
    playerId,
    value,
    period,
    gameClockRemaining,
    occurredAt,
    metadata,
    reversible,
  ];
}

class ControlTableSession extends Equatable {
  ControlTableSession({
    required this.id,
    required String organizationId,
    required this.matchId,
    required this.status,
    required this.homeTeam,
    required this.awayTeam,
    required this.score,
    required this.clock,
    required this.period,
    required this.possession,
    required List<MatchEvent> events,
    required this.createdAt,
    required this.updatedAt,
    this.finishedAt,
  }) : organizationId = requireOrganizationId(organizationId),
       events = List.unmodifiable(events) {
    if (homeTeam.organizationId != organizationId ||
        awayTeam.organizationId != organizationId ||
        events.any((event) => event.organizationId != organizationId)) {
      throw const TenantMismatch();
    }
  }

  final String id;
  final String matchId;
  final ControlTableStatus status;
  final ControlTableTeam homeTeam;
  final ControlTableTeam awayTeam;
  final ScoreState score;
  final GameClock clock;
  final GamePeriod period;
  final PossessionSide possession;
  final List<MatchEvent> events;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? finishedAt;
  final String organizationId;

  bool get isFinished => status == ControlTableStatus.finished;

  ControlTableSession copyWith({
    ControlTableStatus? status,
    ControlTableTeam? homeTeam,
    ControlTableTeam? awayTeam,
    ScoreState? score,
    GameClock? clock,
    GamePeriod? period,
    PossessionSide? possession,
    List<MatchEvent>? events,
    DateTime? updatedAt,
    DateTime? finishedAt,
  }) => ControlTableSession(
    id: id,
    matchId: matchId,
    status: status ?? this.status,
    homeTeam: homeTeam ?? this.homeTeam,
    awayTeam: awayTeam ?? this.awayTeam,
    score: score ?? this.score,
    clock: clock ?? this.clock,
    period: period ?? this.period,
    possession: possession ?? this.possession,
    events: events ?? this.events,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    organizationId: organizationId,
  );

  @override
  List<Object?> get props => [
    id,
    matchId,
    status,
    homeTeam,
    awayTeam,
    score,
    clock,
    period,
    possession,
    events,
    createdAt,
    updatedAt,
    finishedAt,
    organizationId,
  ];
}
