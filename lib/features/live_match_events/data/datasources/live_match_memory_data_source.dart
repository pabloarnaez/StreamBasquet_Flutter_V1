import 'dart:async';

import '../../../control_table/domain/entities/control_table_models.dart';
import '../../domain/entities/live_match_models.dart';
import '../../domain/exceptions/live_match_exception.dart';
import '../../domain/services/live_match_projector.dart';
import '../../../../core/errors/tenant_exception.dart';

class LiveMatchMemoryDataSource {
  LiveMatchMemoryDataSource({
    this.projector = const LiveMatchProjector(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final LiveMatchProjector projector;
  final DateTime Function() _now;
  final Map<String, LiveMatchFeed> _feeds = {};
  final Map<String, StreamController<LiveMatchFeed?>> _controllers = {};

  Future<PublicMatchSnapshot?> getSnapshot(
    String organizationId,
    String matchId,
  ) async {
    final key = _key(organizationId, matchId);
    final feed = _feeds[key];
    return feed == null ? null : _copyFeed(feed).snapshot;
  }

  Future<List<PublicMatchEvent>> getEventsAfter(
    String organizationId,
    String matchId,
    int sourceSequence,
  ) async {
    final key = _key(organizationId, matchId);
    return List.unmodifiable(
      (_feeds[key]?.events ?? const <PublicMatchEvent>[])
          .where((event) => event.sourceSequence > sourceSequence)
          .map(_copyEvent),
    );
  }

  Stream<LiveMatchFeed?> watchFeed(String organizationId, String matchId) {
    final key = _key(organizationId, matchId);
    StreamSubscription<LiveMatchFeed?>? subscription;
    late final StreamController<LiveMatchFeed?> output;
    output = StreamController<LiveMatchFeed?>(
      onListen: () {
        subscription = _controller(key).stream.listen(
          (feed) => output.add(feed == null ? null : _copyFeed(feed)),
          onError: output.addError,
          onDone: output.close,
        );
        final current = _feeds[key];
        output.add(current == null ? null : _copyFeed(current));
      },
      onCancel: () => subscription?.cancel(),
    );
    return output.stream;
  }

  Future<LiveMatchFeed> rebuildFeed(
    String organizationId,
    ControlTableSession session,
  ) async {
    requireOrganizationId(organizationId);
    if (session.organizationId != organizationId) throw const TenantMismatch();
    final key = _key(organizationId, session.matchId);
    _validateSourceSequence(session);
    final current = _feeds[key];
    if (current?.status == LiveMatchFeedStatus.finished) {
      if (session.events.last.sequence !=
          current!.snapshot.lastSourceSequence) {
        throw const LiveMatchException('El feed finalizado está cerrado.');
      }
      return _copyFeed(current);
    }
    final events = <PublicMatchEvent>[];
    for (final source in session.events) {
      final event = projector.project(
        source,
        events.length + 1,
        organizationId: session.organizationId,
      );
      if (event != null) events.add(event);
    }
    final snapshot = projector.snapshot(session, _now());
    final feed = LiveMatchFeed(
      organizationId: session.organizationId,
      snapshot: snapshot,
      events: events,
      status: snapshot.status,
    );
    final stored = _copyFeed(feed);
    _feeds[key] = stored;
    _controller(key).add(_copyFeed(stored));
    return _copyFeed(stored);
  }

  void _validateSourceSequence(ControlTableSession session) {
    final events = session.events;
    if (events.isEmpty) {
      throw const LiveMatchSequenceGapException(expected: 1, received: 0);
    }
    final seenIds = <String>{};
    for (var index = 0; index < events.length; index++) {
      final expected = index + 1;
      if (events[index].sequence != expected) {
        throw LiveMatchSequenceGapException(
          expected: expected,
          received: events[index].sequence,
        );
      }
      if (!seenIds.add(events[index].id)) {
        throw LiveMatchDuplicateSourceException(events[index].id);
      }
      if (events[index].matchId != session.matchId) {
        throw const LiveMatchException(
          'El evento fuente pertenece a otro partido.',
        );
      }
    }
  }

  void _validateMatchId(String matchId) {
    if (matchId.trim().isEmpty) {
      throw const LiveMatchException('ID de partido inválido.');
    }
  }

  String _key(String organizationId, String matchId) {
    if (organizationId.trim().isEmpty) {
      throw const LiveMatchException('ID de organizaciÃ³n invÃ¡lido.');
    }
    _validateMatchId(matchId);
    return '$organizationId::$matchId';
  }

  StreamController<LiveMatchFeed?> _controller(String matchId) => _controllers
      .putIfAbsent(matchId, () => StreamController<LiveMatchFeed?>.broadcast());

  PublicMatchEvent _copyEvent(PublicMatchEvent event) => PublicMatchEvent(
    id: event.id,
    organizationId: event.organizationId,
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
      organizationId: feed.organizationId,
      snapshot: PublicMatchSnapshot(
        organizationId: snapshot.organizationId,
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
