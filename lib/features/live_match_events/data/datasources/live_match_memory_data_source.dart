import 'dart:async';

import '../../../control_table/domain/entities/control_table_models.dart';
import '../../domain/entities/live_match_models.dart';
import '../../domain/exceptions/live_match_exception.dart';
import '../../domain/services/live_match_projector.dart';

class LiveMatchMemoryDataSource {
  LiveMatchMemoryDataSource({
    this.projector = const LiveMatchProjector(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final LiveMatchProjector projector;
  final DateTime Function() _now;
  final Map<String, LiveMatchFeed> _feeds = {};
  final Map<String, StreamController<LiveMatchFeed?>> _controllers = {};

  Future<PublicMatchSnapshot?> getSnapshot(String matchId) async =>
      _feeds[matchId]?.snapshot;

  Future<List<PublicMatchEvent>> getEventsAfter(
    String matchId,
    int sourceSequence,
  ) async => List.unmodifiable(
    (_feeds[matchId]?.events ?? const <PublicMatchEvent>[])
        .where((event) => event.sourceSequence > sourceSequence)
        .map(_copyEvent),
  );

  Stream<LiveMatchFeed?> watchFeed(String matchId) async* {
    yield _feeds[matchId] == null ? null : _copyFeed(_feeds[matchId]!);
    yield* _controller(matchId).stream;
  }

  Future<LiveMatchFeed> rebuildFeed(ControlTableSession session) async {
    final current = _feeds[session.matchId];
    if (current?.status == LiveMatchFeedStatus.finished &&
        session.events.last.sequence > current!.snapshot.lastSourceSequence) {
      throw const LiveMatchException('El feed finalizado está cerrado.');
    }
    _validateSourceSequence(session.events);
    final events = <PublicMatchEvent>[];
    final seenIds = <String>{};
    final seenSequences = <int>{};
    for (final source in session.events) {
      if (!seenIds.add(source.id) || !seenSequences.add(source.sequence)) {
        continue;
      }
      final event = projector.project(source, events.length + 1);
      if (event != null) events.add(event);
    }
    final snapshot = projector.snapshot(session, _now());
    final feed = LiveMatchFeed(
      snapshot: snapshot,
      events: events,
      status: snapshot.status,
    );
    final stored = _copyFeed(feed);
    _feeds[session.matchId] = stored;
    _controller(session.matchId).add(_copyFeed(stored));
    return _copyFeed(stored);
  }

  void _validateSourceSequence(List<MatchEvent> events) {
    for (var index = 0; index < events.length; index++) {
      final expected = index + 1;
      if (events[index].sequence != expected) {
        throw LiveMatchSequenceGapException(
          expected: expected,
          received: events[index].sequence,
        );
      }
    }
  }

  StreamController<LiveMatchFeed?> _controller(String matchId) => _controllers
      .putIfAbsent(matchId, () => StreamController<LiveMatchFeed?>.broadcast());

  PublicMatchEvent _copyEvent(PublicMatchEvent event) => PublicMatchEvent(
    id: event.id,
    matchId: event.matchId,
    sourceEventId: event.sourceEventId,
    sourceSequence: event.sourceSequence,
    publicSequence: event.publicSequence,
    type: event.type,
    teamId: event.teamId,
    playerId: event.playerId,
    value: event.value,
    period: event.period,
    gameClockRemaining: event.gameClockRemaining,
    occurredAt: event.occurredAt,
    payload: Map<String, Object?>.from(event.payload),
    status: event.status,
  );

  LiveMatchFeed _copyFeed(LiveMatchFeed feed) {
    final snapshot = feed.snapshot;
    PublicTeamState copyTeam(PublicTeamState team) => PublicTeamState(
      id: team.id,
      name: team.name,
      score: team.score,
      teamFouls: team.teamFouls,
      timeoutsRemaining: team.timeoutsRemaining,
      players:
          team.players
              .map(
                (p) => PublicPlayerSnapshot(
                  playerId: p.playerId,
                  name: p.name,
                  jerseyNumber: p.jerseyNumber,
                  isCaptain: p.isCaptain,
                ),
              )
              .toList(),
    );
    return LiveMatchFeed(
      snapshot: PublicMatchSnapshot(
        matchId: snapshot.matchId,
        status: snapshot.status,
        homeTeam: copyTeam(snapshot.homeTeam),
        awayTeam: copyTeam(snapshot.awayTeam),
        scoreboard: PublicScoreboardState(
          homeScore: snapshot.scoreboard.homeScore,
          awayScore: snapshot.scoreboard.awayScore,
          period: snapshot.scoreboard.period,
          possessionTeamId: snapshot.scoreboard.possessionTeamId,
        ),
        clock: PublicGameClockState(
          remaining: snapshot.clock.remaining,
          isRunning: snapshot.clock.isRunning,
        ),
        lastSourceSequence: snapshot.lastSourceSequence,
        generatedAt: snapshot.generatedAt,
      ),
      events: feed.events.map(_copyEvent).toList(),
      status: feed.status,
    );
  }
}
