import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/enums/match_status.dart';
import '../providers/match_providers.dart';

class MatchListPage extends ConsumerStatefulWidget {
  const MatchListPage({super.key});

  @override
  ConsumerState<MatchListPage> createState() => _MatchListPageState();
}

class _MatchListPageState extends ConsumerState<MatchListPage> {
  String? _filterSeasonId;
  MatchStatus? _filterStatus;
  String? _filterTeamId;

  @override
  Widget build(BuildContext context) {
    final matchesAsync = ref.watch(matchListProvider);
    final teamsAsync = ref.watch(teamListProvider);
    final seasonsAsync = ref.watch(seasonListProvider);

    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Partidos'),
        actions: [
          IconButton(
            tooltip: 'Crear partido',
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/partidos/nuevo'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(context, seasonsAsync, teamsAsync),
          const Divider(height: 1),
          Expanded(
            child: matchesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (matches) {
                var filtered = matches.toList();
                if (_filterSeasonId != null) {
                  filtered =
                      filtered
                          .where((m) => m.seasonId == _filterSeasonId)
                          .toList();
                }
                if (_filterStatus != null) {
                  filtered =
                      filtered.where((m) => m.status == _filterStatus).toList();
                }
                if (_filterTeamId != null) {
                  filtered =
                      filtered
                          .where(
                            (m) =>
                                m.homeTeamId == _filterTeamId ||
                                m.awayTeamId == _filterTeamId,
                          )
                          .toList();
                }
                if (filtered.isEmpty) {
                  return const SBEmptyState(
                    icon: Icons.event_outlined,
                    message: 'No hay partidos',
                    actionLabel: 'Crear partido',
                  );
                }
                final teams = teamsAsync.valueOrNull ?? [];
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(matchListProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: filtered.length,
                    separatorBuilder:
                        (_, __) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final match = filtered[index];
                      final homeTeam = _teamName(teams, match.homeTeamId);
                      final awayTeam = _teamName(teams, match.awayTeamId);
                      final dateStr =
                          '${match.scheduledAt.day}/${match.scheduledAt.month}/${match.scheduledAt.year} ${match.scheduledAt.hour.toString().padLeft(2, '0')}:${match.scheduledAt.minute.toString().padLeft(2, '0')}';
                      return SBCard(
                        child: InkWell(
                          onTap: () => context.push('/partidos/${match.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        homeTeam,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xs,
                                      ),
                                      child: Text(
                                        'vs',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        awayTeam,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      size: 14,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      dateStr,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    if (match.venue != null) ...[
                                      Icon(
                                        Icons.location_on,
                                        size: 14,
                                        color: Theme.of(context).disabledColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          match.venue!,
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.bodySmall,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _statusColor(
                                        match.status,
                                      ).withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      match.status.displayName,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall?.copyWith(
                                        color: _statusColor(match.status),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/partidos/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo partido'),
      ),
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

  Widget _buildFilters(
    BuildContext context,
    AsyncValue<List<dynamic>> seasonsAsync,
    AsyncValue<List<dynamic>> teamsAsync,
  ) {
    final seasons = seasonsAsync.valueOrNull ?? [];
    final teams = teamsAsync.valueOrNull ?? [];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _filterDropdown<String>(
              hint: 'Temporada',
              value: _filterSeasonId,
              items: [
                const DropdownMenuItem(value: null, child: Text('Todas')),
                ...seasons.map(
                  (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                ),
              ],
              onChanged: (v) => setState(() => _filterSeasonId = v),
            ),
            const SizedBox(width: AppSpacing.sm),
            _filterDropdown<MatchStatus>(
              hint: 'Estado',
              value: _filterStatus,
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                ...MatchStatus.values.map(
                  (s) => DropdownMenuItem(value: s, child: Text(s.displayName)),
                ),
              ],
              onChanged: (v) => setState(() => _filterStatus = v),
            ),
            const SizedBox(width: AppSpacing.sm),
            _filterDropdown<String>(
              hint: 'Equipo',
              value: _filterTeamId,
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                ...teams.map(
                  (t) => DropdownMenuItem(value: t.id, child: Text(t.name)),
                ),
              ],
              onChanged: (v) => setState(() => _filterTeamId = v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterDropdown<T>({
    required String hint,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return SizedBox(
      width: 140,
      child: DropdownButtonFormField<T>(
        value: value,
        decoration: InputDecoration(
          labelText: hint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          border: const OutlineInputBorder(),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
