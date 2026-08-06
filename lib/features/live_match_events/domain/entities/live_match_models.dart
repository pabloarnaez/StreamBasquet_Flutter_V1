import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

enum PublicMatchEventStatus { pending, published, corrected, reverted }

enum PublicMatchEventType {
  matchStarted,
  clockStarted,
  clockPaused,
  scoreChanged,
  teamFoulChanged,
  timeoutUsed,
  possessionChanged,
  periodStarted,
  periodEnded,
  matchFinished,
  correction,
  eventReverted,
}

enum LiveMatchFeedStatus {
  loading,
  live,
  paused,
  finished,
  reconnecting,
  sequenceGap,
  error,
}

class PublicMatchEvent extends Equatable {
  PublicMatchEvent({
    required this.id,
    required String organizationId,
    required this.matchId,
    required this.sourceEventId,
    required this.sourceSequence,
    required this.publicSequence,
    required this.type,
    required this.period,
    required this.gameClockRemaining,
    required this.occurredAt,
    required Map<String, Object?> payload,
    this.teamId,
    this.playerId,
    this.value,
    this.status = PublicMatchEventStatus.published,
  }) : organizationId = requireOrganizationId(organizationId),
       payload = _freezeMap(payload);

  final String id;
  final String matchId;
  final String sourceEventId;
  final int sourceSequence;
  final int publicSequence;
  final PublicMatchEventType type;
  final String? teamId;
  final String? playerId;
  final int? value;
  final int period;
  final Duration gameClockRemaining;
  final DateTime occurredAt;
  final Map<String, Object?> payload;
  final PublicMatchEventStatus status;
  final String organizationId;

  @override
  List<Object?> get props => [
    id,
    matchId,
    sourceEventId,
    sourceSequence,
    publicSequence,
    type,
    teamId,
    playerId,
    value,
    period,
    gameClockRemaining,
    occurredAt,
    payload,
    status,
    organizationId,
  ];
}

Map<String, Object?> _freezeMap(Map<String, Object?> source) =>
    Map.unmodifiable(
      source.map((key, value) => MapEntry(key, _freezeValue(value))),
    );

Object? _freezeValue(Object? value) => switch (value) {
  Map<String, Object?> map => _freezeMap(map),
  List<Object?> list => List.unmodifiable(list.map(_freezeValue)),
  Set<Object?> set => Set.unmodifiable(set.map(_freezeValue)),
  _ => value,
};

class PublicPlayerSnapshot extends Equatable {
  const PublicPlayerSnapshot({
    required this.playerId,
    required this.name,
    required this.jerseyNumber,
    required this.isCaptain,
  });
  final String playerId;
  final String name;
  final int? jerseyNumber;
  final bool isCaptain;
  @override
  List<Object?> get props => [playerId, name, jerseyNumber, isCaptain];
}

class PublicTeamState extends Equatable {
  PublicTeamState({
    required this.id,
    required this.name,
    required this.score,
    required this.teamFouls,
    required this.timeoutsRemaining,
    required List<PublicPlayerSnapshot> players,
  }) : players = List.unmodifiable(players);
  final String id;
  final String name;
  final int score;
  final int teamFouls;
  final int timeoutsRemaining;
  final List<PublicPlayerSnapshot> players;
  @override
  List<Object?> get props => [
    id,
    name,
    score,
    teamFouls,
    timeoutsRemaining,
    players,
  ];
}

class PublicGameClockState extends Equatable {
  const PublicGameClockState({
    required this.remaining,
    required this.isRunning,
  });
  final Duration remaining;
  final bool isRunning;
  @override
  List<Object> get props => [remaining, isRunning];
}

class PublicScoreboardState extends Equatable {
  const PublicScoreboardState({
    required this.homeScore,
    required this.awayScore,
    required this.period,
    required this.possessionTeamId,
  });
  final int homeScore;
  final int awayScore;
  final int period;
  final String? possessionTeamId;
  @override
  List<Object?> get props => [homeScore, awayScore, period, possessionTeamId];
}

class PublicMatchSnapshot extends Equatable {
  PublicMatchSnapshot({
    required String organizationId,
    required this.matchId,
    required this.status,
    required this.homeTeam,
    required this.awayTeam,
    required this.scoreboard,
    required this.clock,
    required this.lastSourceSequence,
    required this.generatedAt,
  }) : organizationId = requireOrganizationId(organizationId);
  final String organizationId;
  final String matchId;
  final LiveMatchFeedStatus status;
  final PublicTeamState homeTeam;
  final PublicTeamState awayTeam;
  final PublicScoreboardState scoreboard;
  final PublicGameClockState clock;
  final int lastSourceSequence;
  final DateTime generatedAt;
  @override
  List<Object> get props => [
    organizationId,
    matchId,
    status,
    homeTeam,
    awayTeam,
    scoreboard,
    clock,
    lastSourceSequence,
    generatedAt,
  ];
}

class LiveMatchFeed extends Equatable {
  LiveMatchFeed({
    required String organizationId,
    required this.snapshot,
    required List<PublicMatchEvent> events,
    required this.status,
  }) : organizationId = requireOrganizationId(organizationId),
       events = List.unmodifiable(events) {
    if (snapshot.organizationId != organizationId ||
        events.any((event) => event.organizationId != organizationId)) {
      throw const TenantMismatch();
    }
  }
  final String organizationId;
  final PublicMatchSnapshot snapshot;
  final List<PublicMatchEvent> events;
  final LiveMatchFeedStatus status;
  @override
  List<Object> get props => [organizationId, snapshot, events, status];
}
