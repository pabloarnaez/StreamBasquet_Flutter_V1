import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';

class EquiposPage extends ConsumerStatefulWidget {
  const EquiposPage({super.key});

  @override
  ConsumerState<EquiposPage> createState() => _EquiposPageState();
}

class _EquiposPageState extends ConsumerState<EquiposPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamsAsync = ref.watch(teamListProvider);
    final clubsAsync = ref.watch(clubListProvider);

    return SBScaffold(
      appBar: const SBAppBar(title: Text('Equipos')),
      body: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Buscar equipo...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: teamsAsync.when(
              loading: () => const SBLoading(),
              error:
                  (e, _) => SBEmptyState(
                    icon: Icons.error_outline,
                    message: 'Error al cargar equipos: $e',
                  ),
              data: (teams) {
                if (teams.isEmpty) {
                  return const SBEmptyState(
                    icon: Icons.people_alt_outlined,
                    message: 'No hay equipos registrados',
                  );
                }
                final clubs = clubsAsync.valueOrNull ?? [];
                final filtered =
                    _query.isEmpty
                        ? teams
                        : teams
                            .where(
                              (t) =>
                                  t.name.toLowerCase().contains(_query) ||
                                  (t.shortName?.toLowerCase().contains(
                                        _query,
                                      ) ??
                                      false),
                            )
                            .toList();
                if (filtered.isEmpty) {
                  return const SBEmptyState(
                    icon: Icons.search_off,
                    message: 'Ningún equipo coincide con la búsqueda',
                  );
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final team = filtered[index];
                    final club = clubById(clubs, team.clubId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SBCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              team.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Row(
                              children: [
                                Icon(
                                  Icons.groups,
                                  size: 16,
                                  color: Theme.of(context).disabledColor,
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Text(
                                  club?.name ?? 'Sin club',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            if (team.shortName != null) ...[
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                'Alias: ${team.shortName}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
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

  dynamic clubById(List<dynamic> clubs, String? clubId) {
    try {
      return clubs.cast<dynamic>().firstWhere(
        (c) => c.id == clubId,
        orElse: () => null,
      );
    } catch (_) {
      return null;
    }
  }
}
