import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../providers/tournament_providers.dart';

class RosterListPage extends ConsumerWidget {
  const RosterListPage({
    super.key,
    required this.clubId,
    required this.categoryId,
    required this.teamId,
  });

  final String clubId;
  final String categoryId;
  final String teamId;

  String get _basePath =>
      '/clubes/$clubId/categorias/$categoryId/equipos/$teamId/planteles';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rostersAsync = ref.watch(rostersByTeamProvider(teamId));
    final seasonsAsync = ref.watch(seasonListProvider);

    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Planteles'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Crear plantel',
            icon: const Icon(Icons.add),
            onPressed: () => context.push('$_basePath/nuevo'),
          ),
        ],
      ),
      body: rostersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (rosters) {
          if (rosters.isEmpty) {
            return SBEmptyState(
              icon: Icons.groups_outlined,
              message:
                  'No hay planteles. Creá el primer plantel temporal de este equipo.',
              actionLabel: 'Crear plantel',
              onAction: () => context.push('$_basePath/nuevo'),
            );
          }

          final seasons = seasonsAsync.valueOrNull ?? [];
          return RefreshIndicator(
            onRefresh: () => ref.refresh(rosterListProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: rosters.length,
              separatorBuilder:
                  (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final roster = rosters[index];
                final season =
                    seasons
                        .where((item) => item.id == roster.seasonId)
                        .firstOrNull;
                return SBCard(
                  child: InkWell(
                    onTap: () => context.push('$_basePath/${roster.id}'),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          roster.isCurrent
                              ? Icons.groups
                              : Icons.inventory_2_outlined,
                        ),
                      ),
                      title: Text(roster.name),
                      subtitle: Text(
                        '${season?.name ?? roster.seasonId} · '
                        '${roster.status.displayName}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('$_basePath/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo plantel'),
      ),
    );
  }
}
