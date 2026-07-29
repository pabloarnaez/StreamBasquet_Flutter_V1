import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../providers/match_providers.dart';

class PartidosPage extends ConsumerStatefulWidget {
  const PartidosPage({super.key});

  @override
  ConsumerState<PartidosPage> createState() => _PartidosPageState();
}

class _PartidosPageState extends ConsumerState<PartidosPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const _statusLabels = <String, String>{
    'scheduled': 'Programado',
    'live': 'En Vivo',
    'finished': 'Finalizado',
    'cancelled': 'Cancelado',
  };

  String _statusLabel(String? status) =>
      _statusLabels[status] ?? status ?? 'Desconocido';

  Color _statusColor(String? status, ThemeData theme) {
    switch (status) {
      case 'live':
        return Colors.green;
      case 'finished':
        return theme.disabledColor;
      case 'cancelled':
        return Colors.red;
      default:
        return theme.colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchesAsync = ref.watch(matchesProvider);
    final teamsAsync = ref.watch(teamListProvider);

    return SBScaffold(
      appBar: const SBAppBar(title: Text('Partidos')),
      body: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Buscar partido...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: matchesAsync.when(
              loading: () => const SBLoading(),
              error:
                  (e, _) => SBEmptyState(
                    icon: Icons.error_outline,
                    message: 'Error al cargar partidos: $e',
                  ),
              data: (matches) {
                if (matches.isEmpty) {
                  return const SBEmptyState(
                    icon: Icons.event_outlined,
                    message: 'No hay partidos programados',
                  );
                }
                final teams = teamsAsync.valueOrNull ?? [];
                final filtered =
                    _query.isEmpty
                        ? matches
                        : matches
                            .where(
                              (m) =>
                                  _teamName(
                                    teams,
                                    m.homeTeamId,
                                  ).toLowerCase().contains(_query) ||
                                  _teamName(
                                    teams,
                                    m.awayTeamId,
                                  ).toLowerCase().contains(_query) ||
                                  _statusLabel(
                                    m.status,
                                  ).toLowerCase().contains(_query),
                            )
                            .toList();
                if (filtered.isEmpty) {
                  return const SBEmptyState(
                    icon: Icons.search_off,
                    message: 'Ningún partido coincide con la búsqueda',
                  );
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final match = filtered[index];
                    final homeTeam = _teamName(teams, match.homeTeamId);
                    final awayTeam = _teamName(teams, match.awayTeamId);
                    final dateStr =
                        match.startTime != null
                            ? DateFormat(
                              'dd/MM/yyyy HH:mm',
                            ).format(match.startTime!)
                            : 'Fecha por definir';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SBCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    homeTeam,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Text(
                                  ' vs ',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Expanded(
                                  child: Text(
                                    awayTeam,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Theme.of(context).disabledColor,
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Text(
                                  dateStr,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(
                                      match.status,
                                      Theme.of(context),
                                    ).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _statusLabel(match.status),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall?.copyWith(
                                      color: _statusColor(
                                        match.status,
                                        Theme.of(context),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Detalle del partido ${match.id} - próximamente',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Ver Partido'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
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
}
