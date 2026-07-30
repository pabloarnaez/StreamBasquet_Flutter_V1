import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../remote_sync/presentation/widgets/remote_sync_status_panel.dart';
import '../../application/providers/live_match_providers.dart';
import '../../domain/entities/live_match_models.dart';

class LiveMatchPage extends ConsumerWidget {
  const LiveMatchPage({super.key, required this.matchId});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(liveMatchControllerProvider(matchId));
    return Scaffold(
      appBar: AppBar(title: const Text('Partido en vivo')),
      body: feed.when(
        loading:
            () => const SbLoadingIndicator(label: 'Conectando con el partido'),
        error:
            (error, _) => SbErrorState(
              title: 'No se pudo abrir el partido',
              message: '$error',
              onRetry:
                  () =>
                      ref
                          .read(liveMatchControllerProvider(matchId).notifier)
                          .refresh(),
            ),
        data:
            (value) => RefreshIndicator(
              onRefresh:
                  () =>
                      ref
                          .read(liveMatchControllerProvider(matchId).notifier)
                          .refresh(),
              child: _LiveMatchContent(feed: value, matchId: matchId),
            ),
      ),
    );
  }
}

class _LiveMatchContent extends StatelessWidget {
  const _LiveMatchContent({required this.feed, required this.matchId});
  final LiveMatchFeed feed;
  final String matchId;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= SbBreakpoints.desktop;
        final score = _Scoreboard(snapshot: feed.snapshot, desktop: desktop);
        final events = _EventFeed(events: feed.events);
        return ListView(
          key: const ValueKey('live-match-scroll'),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SbResponsiveContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SbSectionHeader(
                    title: 'Marcador público',
                    subtitle:
                        'Solo lectura · actualizado desde Mesa de Control',
                    action: _ConnectionBadge(status: feed.status),
                  ),
                  const SizedBox(height: SbSpacing.sm),
                  RemoteSyncStatusPanel(matchId: matchId),
                  const SizedBox(height: SbSpacing.lg),
                  if (desktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: score),
                        const SizedBox(width: SbSpacing.lg),
                        Expanded(flex: 2, child: events),
                      ],
                    )
                  else ...[
                    score,
                    const SizedBox(height: SbSpacing.lg),
                    events,
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({required this.snapshot, required this.desktop});
  final PublicMatchSnapshot snapshot;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final clock = snapshot.clock.remaining;
    final clockText =
        '${clock.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
        '${clock.inSeconds.remainder(60).toString().padLeft(2, '0')}';
    Widget team(PublicTeamState value, bool hasPossession) => Expanded(
      child: Column(
        children: [
          Icon(
            hasPossession ? Icons.sports_basketball : Icons.shield_outlined,
            semanticLabel: hasPossession ? 'Tiene la posesión' : null,
          ),
          const SizedBox(height: SbSpacing.sm),
          Text(
            value.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            '${value.score}',
            style: Theme.of(context).textTheme.displayMedium,
          ),
          Text('Faltas ${value.teamFouls}'),
          Text('Tiempos ${value.timeoutsRemaining}'),
        ],
      ),
    );
    return SbCard(
      semanticLabel: 'Marcador del partido',
      child: Column(
        children: [
          Text(
            clockText,
            key: const ValueKey('live-clock'),
            style: Theme.of(context).textTheme.displayLarge,
          ),
          Text('Período ${snapshot.scoreboard.period}'),
          const SizedBox(height: SbSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              team(
                snapshot.homeTeam,
                snapshot.scoreboard.possessionTeamId == snapshot.homeTeam.id,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: SbSpacing.sm),
                child: Text(
                  '—',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              team(
                snapshot.awayTeam,
                snapshot.scoreboard.possessionTeamId == snapshot.awayTeam.id,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventFeed extends StatelessWidget {
  const _EventFeed({required this.events});
  final List<PublicMatchEvent> events;

  @override
  Widget build(BuildContext context) {
    final recent = events.reversed.take(12).toList();
    return SbCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Últimos eventos',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: SbSpacing.sm),
          if (recent.isEmpty)
            const SbEmptyState(
              title: 'Todavía no hay eventos públicos',
              message: 'El feed aparecerá cuando comience el partido.',
            )
          else
            for (final event in recent)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Text('${event.publicSequence}')),
                title: Text(_eventLabel(event.type)),
                subtitle: Text(
                  'P${event.period} · ${_clock(event.gameClockRemaining)}',
                ),
              ),
        ],
      ),
    );
  }

  String _eventLabel(PublicMatchEventType type) => switch (type) {
    PublicMatchEventType.matchStarted => 'Partido iniciado',
    PublicMatchEventType.clockStarted => 'Reloj iniciado',
    PublicMatchEventType.clockPaused => 'Reloj pausado',
    PublicMatchEventType.scoreChanged => 'Marcador actualizado',
    PublicMatchEventType.teamFoulChanged => 'Falta de equipo',
    PublicMatchEventType.timeoutUsed => 'Tiempo muerto',
    PublicMatchEventType.possessionChanged => 'Cambio de posesión',
    PublicMatchEventType.periodStarted => 'Período iniciado',
    PublicMatchEventType.periodEnded => 'Período finalizado',
    PublicMatchEventType.matchFinished => 'Partido finalizado',
    PublicMatchEventType.correction => 'Corrección',
    PublicMatchEventType.eventReverted => 'Evento revertido',
  };

  String _clock(Duration value) =>
      '${value.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
      '${value.inSeconds.remainder(60).toString().padLeft(2, '0')}';
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.status});
  final LiveMatchFeedStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = switch (status) {
      LiveMatchFeedStatus.live => ('En vivo', SbStatusTone.success),
      LiveMatchFeedStatus.paused => ('Pausado', SbStatusTone.warning),
      LiveMatchFeedStatus.finished => ('Finalizado', SbStatusTone.neutral),
      LiveMatchFeedStatus.reconnecting => ('Reconectando', SbStatusTone.info),
      LiveMatchFeedStatus.sequenceGap => (
        'Secuencia incompleta',
        SbStatusTone.error,
      ),
      LiveMatchFeedStatus.error => ('Error', SbStatusTone.error),
      LiveMatchFeedStatus.loading => ('Cargando', SbStatusTone.info),
    };
    return SbStatusBadge(label: label, tone: tone, icon: Icons.wifi);
  }
}
