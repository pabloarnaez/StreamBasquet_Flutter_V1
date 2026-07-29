import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../providers/player_providers.dart';

class PlayersPage extends ConsumerStatefulWidget {
  const PlayersPage({super.key});

  @override
  ConsumerState<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends ConsumerState<PlayersPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playersAsync = ref.watch(playerListProvider);
    final teamsAsync = ref.watch(teamListProvider);

    return SBScaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/jugadores/nuevo'),
        child: const Icon(Icons.add),
      ),
      appBar: const SBAppBar(title: Text('Jugadores')),
      body: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Buscar jugador...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: playersAsync.when(
              loading: () => const SBLoading(),
              error:
                  (e, _) => SBEmptyState(
                    icon: Icons.error_outline,
                    message: 'Error al cargar jugadores: $e',
                    actionLabel: 'Reintentar',
                    onAction: () => ref.invalidate(playerListProvider),
                  ),
              data: (players) {
                if (players.isEmpty) {
                  return SBEmptyState(
                    icon: Icons.people_outlined,
                    message: 'No hay jugadores registrados',
                    actionLabel: 'Agregar Jugador',
                    onAction: () => context.push('/jugadores/nuevo'),
                  );
                }
                final teams = teamsAsync.valueOrNull ?? [];
                final filtered =
                    _query.isEmpty
                        ? players
                        : players
                            .where(
                              (p) =>
                                  p.person.fullName.toLowerCase().contains(
                                    _query,
                                  ) ||
                                  (p.position?.displayName
                                          .toLowerCase()
                                          .contains(_query) ??
                                      false) ||
                                  (p.number?.toString().contains(_query) ??
                                      false),
                            )
                            .toList();
                if (filtered.isEmpty) {
                  return const SBEmptyState(
                    icon: Icons.search_off,
                    message: 'Ningún jugador coincide con la búsqueda',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(playerListProvider),
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final player = filtered[index];
                      final activeTeamId =
                          ref
                              .watch(activeTeamIdForPlayerProvider(player.id))
                              .valueOrNull;
                      final team = teamById(teams, activeTeamId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: SBCard(
                          child: InkWell(
                            borderRadius: AppRadius.medium,
                            onTap:
                                () => context.push('/jugadores/${player.id}'),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor:
                                      Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer,
                                  child: Text(
                                    player.number?.toString() ?? '?',
                                    style: TextStyle(
                                      color:
                                          Theme.of(
                                            context,
                                          ).colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        player.person.fullName,
                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.xxs),
                                      Row(
                                        children: [
                                          if (player.position != null)
                                            Text(
                                              player.position!.displayName,
                                              style:
                                                  Theme.of(
                                                    context,
                                                  ).textTheme.bodySmall,
                                            ),
                                          if (player.position != null &&
                                              team != null)
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                          if (team != null)
                                            Text(
                                              team.name,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodySmall?.copyWith(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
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
    );
  }

  dynamic teamById(List<dynamic> teams, String? teamId) {
    try {
      return teams.cast<dynamic>().firstWhere(
        (t) => t.id == teamId,
        orElse: () => null,
      );
    } catch (_) {
      return null;
    }
  }
}
