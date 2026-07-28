import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/dialog/sb_confirm_dialog.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../players/presentation/providers/player_providers.dart';
import '../providers/club_providers.dart';

class TeamDetailPage extends ConsumerWidget {
  final String clubId;
  final String categoryId;
  final String teamId;

  const TeamDetailPage({super.key, required this.clubId, required this.categoryId, required this.teamId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(teamListProvider);
    final clubsAsync = ref.watch(clubListProvider);
    final categoriesAsync = ref.watch(categoryListProvider);
    final playersAsync = ref.watch(playerListProvider);

    return teamsAsync.when(
      loading: () => const SBScaffold(
        appBar: SBAppBar(title: Text('Detalle del Equipo')),
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SBScaffold(
        appBar: SBAppBar(
          title: const Text('Detalle del Equipo'),
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
        ),
        body: Center(child: Text('Error: $e')),
      ),
      data: (teams) {
        final team = teams.where((t) => t.id == teamId).firstOrNull;
        if (team == null) {
          return SBScaffold(
            appBar: SBAppBar(
              title: const Text('Detalle del Equipo'),
              leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
            ),
            body: const Center(child: Text('Equipo no encontrado')),
          );
        }

        final clubs = clubsAsync.valueOrNull ?? [];
        final club = clubs.where((c) => c.id == clubId).firstOrNull;
        final categories = categoriesAsync.valueOrNull ?? [];
        final category = categories.where((c) => c.id == (team.categoryId ?? categoryId)).firstOrNull;
        final players = playersAsync.valueOrNull ?? [];
        final teamPlayers = players.where((p) => p.teamId == teamId).toList();

        return SBScaffold(
          appBar: SBAppBar(
            title: Text(team.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/clubes/$clubId/categorias/${team.categoryId ?? categoryId}/equipos/$teamId/edit'),
              ),
            ],
          ),
          body: ListView(
            children: [
              SBCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.people_alt,
                          size: 36,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Text(
                        team.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    if (team.shortName != null)
                      Center(
                        child: Text(
                          team.shortName!,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SBCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Información',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(label: 'ID', value: team.id),
                    _InfoRow(label: 'Club', value: club?.name ?? 'Sin club'),
                    _InfoRow(label: 'Categoría', value: category?.name ?? team.categoryId ?? 'Sin categoría'),
                    if (team.branch != null) _InfoRow(label: 'Rama', value: team.branch!),
                    _InfoRow(label: 'Jugadores', value: teamPlayers.length.toString()),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Jugadores',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      context.push('/jugadores/nuevo');
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (teamPlayers.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(
                    child: Text(
                      'No hay jugadores en este equipo',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).disabledColor,
                          ),
                    ),
                  ),
                )
              else
                ...teamPlayers.map(
                  (player) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: SBCard(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => context.push('/jugadores/${player.id}'),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                            child: Text(
                              player.number?.toString() ?? '?',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(player.person.fullName),
                          subtitle: Text(player.position?.displayName ?? 'Sin posición'),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    SBConfirmDialog.show(
                      context,
                      title: 'Eliminar Equipo',
                      message: '¿Estás seguro de eliminar "${team.name}"? Esta acción no se puede deshacer.',
                      confirmLabel: 'Eliminar',
                      confirmColor: Colors.red,
                      onConfirm: () async {
                        await ref.read(teamListProvider.notifier).deleteTeam(teamId);
                        if (context.mounted) context.pop();
                      },
                    );
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text('Eliminar Equipo', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
}
