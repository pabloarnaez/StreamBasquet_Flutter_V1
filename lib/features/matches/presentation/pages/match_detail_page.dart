import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../control_table/application/providers/control_table_providers.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/enums/match_status.dart';
import '../providers/match_providers.dart';
import '../widgets/cancel_match_dialog.dart';
import '../widgets/reschedule_match_dialog.dart';

class MatchDetailPage extends ConsumerWidget {
  final String matchId;

  const MatchDetailPage({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchAsync = ref.watch(matchByIdProvider(matchId));
    final teamsAsync = ref.watch(teamListProvider);
    final seasonsAsync = ref.watch(seasonListProvider);
    final controlTableReadiness = ref.watch(
      lockedConvocationsReadinessProvider(matchId),
    );

    return matchAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Partido')),
            body: Center(child: CircularProgressIndicator()),
          ),
      error:
          (e, _) => SBScaffold(
            appBar: SBAppBar(
              title: const Text('Partido'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: Center(child: Text('Error: $e')),
          ),
      data: (match) {
        if (match == null) {
          return SBScaffold(
            appBar: SBAppBar(
              title: const Text('Partido'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(child: Text('Partido no encontrado')),
          );
        }

        final teams = teamsAsync.valueOrNull ?? [];
        final seasons = seasonsAsync.valueOrNull ?? [];
        final homeTeam = _teamName(teams, match.homeTeamId);
        final awayTeam = _teamName(teams, match.awayTeamId);
        final season = seasons.where((s) => s.id == match.seasonId).firstOrNull;
        final dateStr =
            '${match.scheduledAt.day}/${match.scheduledAt.month}/${match.scheduledAt.year}';
        final timeStr =
            '${match.scheduledAt.hour.toString().padLeft(2, '0')}:${match.scheduledAt.minute.toString().padLeft(2, '0')}';

        return SBScaffold(
          appBar: SBAppBar(
            title: Text('$homeTeam vs $awayTeam'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              if (match.isEditable)
                IconButton(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit),
                  onPressed: () => context.push('/partidos/$matchId/editar'),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              SBCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      Text(
                        '$homeTeam vs $awayTeam',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(
                            match.status,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          match.status.displayName,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: _statusColor(match.status)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SBCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow(
                        context,
                        'Temporada',
                        season?.name ?? 'Sin temporada',
                      ),
                      const Divider(),
                      _infoRow(context, 'Fecha', dateStr),
                      const Divider(),
                      _infoRow(context, 'Hora', timeStr),
                      if (match.venue != null) ...[
                        const Divider(),
                        _infoRow(context, 'Sede', match.venue!),
                      ],
                      if (match.round != null) ...[
                        const Divider(),
                        _infoRow(context, 'Jornada', match.round.toString()),
                      ],
                      if (match.matchNumber != null) ...[
                        const Divider(),
                        _infoRow(
                          context,
                          'N° Partido',
                          match.matchNumber.toString(),
                        ),
                      ],
                      if (match.notes != null) ...[
                        const Divider(),
                        _infoRow(context, 'Notas', match.notes!),
                      ],
                      if (match.status == MatchStatus.cancelled) ...[
                        const Divider(),
                        _infoRow(
                          context,
                          'Cancelado el',
                          match.cancelledAt.toString(),
                        ),
                        const Divider(),
                        _infoRow(
                          context,
                          'Motivo',
                          match.cancellationReason ?? 'Sin motivo',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (match.isEditable) _actionButtons(context, ref, match),
              if (match.status == MatchStatus.scheduled)
                _transitionButton(
                  context,
                  ref,
                  match,
                  MatchStatus.inProgress,
                  'Iniciar partido',
                  Colors.green,
                ),
              if (match.status == MatchStatus.draft)
                _transitionButton(
                  context,
                  ref,
                  match,
                  MatchStatus.scheduled,
                  'Programar',
                  Colors.blue,
                ),
              const SizedBox(height: AppSpacing.md),
              SBCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Operación del partido',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ListTile(
                        leading: const Icon(Icons.assignment_ind),
                        title: const Text('Convocatorias'),
                        subtitle: const Text(
                          'Seleccionar jugadores por plantel',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap:
                            () => context.push(
                              '/partidos/$matchId/convocatorias',
                            ),
                      ),
                      const Divider(),
                      controlTableReadiness.when(
                        loading:
                            () => const ListTile(
                              leading: CircularProgressIndicator(),
                              title: Text('Mesa de control'),
                              subtitle: Text('Verificando convocatorias'),
                            ),
                        error:
                            (error, _) => ListTile(
                              leading: const Icon(Icons.error_outline),
                              title: const Text('Mesa de control'),
                              subtitle: Text('$error'),
                              enabled: false,
                            ),
                        data:
                            (readiness) => ListTile(
                              leading: const Icon(Icons.sports_score),
                              title: const Text('Mesa de control'),
                              subtitle: Text(readiness.message),
                              trailing:
                                  readiness.ready
                                      ? const Icon(Icons.chevron_right)
                                      : const Icon(Icons.lock_outline),
                              enabled: readiness.ready,
                              onTap:
                                  readiness.ready
                                      ? () => context.push(
                                        '/partidos/$matchId/mesa-control',
                                      )
                                      : null,
                            ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.live_tv_outlined),
                        title: const Text('Partido en vivo'),
                        subtitle: const Text('Marcador y eventos públicos'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/partidos/$matchId/en-vivo'),
                      ),
                      const Divider(),
                      _comingSoonItem(
                        context,
                        Icons.bar_chart,
                        'Estadísticas',
                        'Estadísticas del partido',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _statusColor(MatchStatus status) {
    switch (status) {
      case MatchStatus.draft:
        return Colors.grey;
      case MatchStatus.scheduled:
        return Colors.blue;
      case MatchStatus.postponed:
        return Colors.orange;
      case MatchStatus.cancelled:
        return Colors.red;
      case MatchStatus.inProgress:
        return Colors.green;
      case MatchStatus.completed:
        return Colors.grey;
    }
  }

  String _teamName(List<dynamic> teams, String teamId) {
    try {
      final team = teams.cast<dynamic>().firstWhere(
        (t) => t.id == teamId,
        orElse: () => null,
      );
      return team?.name ?? 'Equipo #$teamId';
    } catch (_) {
      return 'Equipo #$teamId';
    }
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).disabledColor,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _actionButtons(BuildContext context, WidgetRef ref, dynamic match) {
    return Column(
      children: [
        if (match.isRescheduleable)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _reschedule(context, ref, match),
              icon: const Icon(Icons.schedule),
              label: const Text('Reprogramar'),
            ),
          ),
        if (match.isCancellable) ...[
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _cancel(context, ref, match),
              icon: const Icon(Icons.cancel_outlined, color: Colors.red),
              label: const Text(
                'Cancelar partido',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _transitionButton(
    BuildContext context,
    WidgetRef ref,
    dynamic match,
    MatchStatus targetStatus,
    String label,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () async {
            try {
              await ref
                  .read(matchListProvider.notifier)
                  .transitionStatus(match.id, targetStatus);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$e'), backgroundColor: Colors.red),
                );
              }
            }
          },
          icon: Icon(
            targetStatus == MatchStatus.inProgress
                ? Icons.play_arrow
                : Icons.arrow_forward,
          ),
          label: Text(label),
        ),
      ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    dynamic match,
  ) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => CancelMatchDialog(match: match),
    );
    if (result != null && context.mounted) {
      try {
        await ref
            .read(matchListProvider.notifier)
            .cancelMatch(match.id, result['reason']!);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _reschedule(
    BuildContext context,
    WidgetRef ref,
    dynamic match,
  ) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => RescheduleMatchDialog(match: match),
    );
    if (result != null && context.mounted) {
      try {
        await ref
            .read(matchListProvider.notifier)
            .rescheduleMatch(
              match.id,
              newDateTime: result['scheduledAt'] as DateTime,
              newVenue: result['venue'] as String?,
            );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Widget _comingSoonItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Opacity(
      opacity: 0.4,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Chip(
          label: const Text('Próximamente'),
          visualDensity: VisualDensity.compact,
        ),
        enabled: false,
      ),
    );
  }
}
