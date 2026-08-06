import '../../../control_table/domain/entities/control_table_models.dart';
import '../entities/live_match_models.dart';

class LiveMatchProjector {
  const LiveMatchProjector();

  PublicMatchEvent? project(
    MatchEvent source,
    int publicSequence, {
    required String organizationId,
  }) {
    final mapping = switch (source.type) {
      MatchEventType.clockStarted ||
      MatchEventType.clockResumed => PublicMatchEventType.clockStarted,
      MatchEventType.clockPaused => PublicMatchEventType.clockPaused,
      MatchEventType.scoreAdded => PublicMatchEventType.scoreChanged,
      MatchEventType.scoreCorrected => PublicMatchEventType.correction,
      MatchEventType.teamFoulAdded ||
      MatchEventType.teamFoulCorrected => PublicMatchEventType.teamFoulChanged,
      MatchEventType.timeoutUsed => PublicMatchEventType.timeoutUsed,
      MatchEventType.possessionChanged =>
        PublicMatchEventType.possessionChanged,
      MatchEventType.periodStarted ||
      MatchEventType.periodAdvanced => PublicMatchEventType.periodStarted,
      MatchEventType.periodEnded => PublicMatchEventType.periodEnded,
      MatchEventType.eventUndone => PublicMatchEventType.eventReverted,
      MatchEventType.matchFinished => PublicMatchEventType.matchFinished,
      MatchEventType.sessionCreated || MatchEventType.clockReset => null,
    };
    if (mapping == null) return null;
    return PublicMatchEvent(
      id: '${source.matchId}-public-$publicSequence',
      organizationId: organizationId,
      matchId: source.matchId,
      sourceEventId: source.id,
      sourceSequence: source.sequence,
      publicSequence: publicSequence,
      type: mapping,
      teamId: source.teamId,
      playerId: source.playerId,
      value: source.value,
      period: source.period,
      gameClockRemaining: source.gameClockRemaining,
      occurredAt: source.occurredAt,
      payload: source.metadata,
      status:
          source.type == MatchEventType.eventUndone
              ? PublicMatchEventStatus.reverted
              : source.type == MatchEventType.scoreCorrected ||
                  source.type == MatchEventType.teamFoulCorrected
              ? PublicMatchEventStatus.corrected
              : PublicMatchEventStatus.published,
    );
  }

  PublicMatchSnapshot snapshot(ControlTableSession session, DateTime now) {
    PublicTeamState team(ControlTableTeam source, int score) => PublicTeamState(
      id: source.teamId,
      name: source.teamNameSnapshot,
      score: score,
      teamFouls: source.teamFouls,
      timeoutsRemaining: source.timeoutsRemaining,
      players:
          source.players
              .map(
                (p) => PublicPlayerSnapshot(
                  playerId: p.playerId,
                  name: p.displayNameSnapshot,
                  jerseyNumber: p.jerseyNumberSnapshot,
                  isCaptain: p.isCaptain,
                ),
              )
              .toList(),
    );
    final status = switch (session.status) {
      ControlTableStatus.finished => LiveMatchFeedStatus.finished,
      ControlTableStatus.ready ||
      ControlTableStatus.paused ||
      ControlTableStatus.periodEnded => LiveMatchFeedStatus.paused,
      ControlTableStatus.running => LiveMatchFeedStatus.live,
    };
    final possessionTeamId = switch (session.possession) {
      PossessionSide.home => session.homeTeam.teamId,
      PossessionSide.away => session.awayTeam.teamId,
      PossessionSide.none => null,
    };
    return PublicMatchSnapshot(
      organizationId: session.organizationId,
      matchId: session.matchId,
      status: status,
      homeTeam: team(session.homeTeam, session.score.home),
      awayTeam: team(session.awayTeam, session.score.away),
      scoreboard: PublicScoreboardState(
        homeScore: session.score.home,
        awayScore: session.score.away,
        period: session.period.current,
        possessionTeamId: possessionTeamId,
      ),
      clock: PublicGameClockState(
        remaining: session.clock.remainingDuration,
        isRunning: session.clock.status == GameClockStatus.running,
      ),
      lastSourceSequence:
          session.events.isEmpty ? 0 : session.events.last.sequence,
      generatedAt: now,
    );
  }
}
