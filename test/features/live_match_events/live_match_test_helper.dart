import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';

ControlTableSession liveSession({
  List<MatchEvent>? events,
  ControlTableStatus status = ControlTableStatus.running,
  String homeName = 'Halcones',
  String awayName = 'Leones',
}) {
  final now = DateTime.utc(2026, 7, 29, 18);
  final home = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'home',
    rosterId: 'roster-home',
    convocationId: 'call-home',
    teamNameSnapshot: homeName,
    players: [
      ControlTablePlayer(
        organizationId: 'org-test',
        playerId: 'player-snapshot',
        displayNameSnapshot: 'Ana Snapshot',
        jerseyNumberSnapshot: 7,
        isCaptain: true,
      ),
    ],
    teamFouls: 2,
    timeoutsRemaining: 2,
  );
  final away = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'away',
    rosterId: 'roster-away',
    convocationId: 'call-away',
    teamNameSnapshot: awayName,
    players: [],
    teamFouls: 1,
  );
  final sourceEvents =
      events ??
      [
        matchEvent(1, MatchEventType.sessionCreated),
        matchEvent(2, MatchEventType.scoreAdded, teamId: 'home', value: 2),
      ];
  return ControlTableSession(
    id: 'control-match',
    organizationId: 'org-test',
    matchId: 'match',
    status: status,
    homeTeam: home,
    awayTeam: away,
    score: const ScoreState(home: 2, away: 0),
    clock: GameClock(
      initialDuration: const Duration(minutes: 10),
      remainingDuration: const Duration(minutes: 8, seconds: 30),
      status:
          status == ControlTableStatus.finished
              ? GameClockStatus.finished
              : GameClockStatus.running,
      lastStartedAt: now,
    ),
    period: const GamePeriod(),
    possession: PossessionSide.home,
    events: sourceEvents,
    createdAt: now,
    updatedAt: now,
    finishedAt: status == ControlTableStatus.finished ? now : null,
  );
}

MatchEvent matchEvent(
  int sequence,
  MatchEventType type, {
  String? teamId,
  int? value,
  Map<String, Object?> metadata = const {},
}) => MatchEvent(
  organizationId: 'org-test',
  id: 'source-$sequence',
  matchId: 'match',
  sequence: sequence,
  type: type,
  teamId: teamId,
  value: value,
  period: 1,
  gameClockRemaining: const Duration(minutes: 8),
  occurredAt: DateTime.utc(2026, 7, 29, 18, sequence),
  metadata: metadata,
  reversible: false,
);
