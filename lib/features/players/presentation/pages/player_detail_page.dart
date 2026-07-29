import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/dialog/sb_confirm_dialog.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../providers/player_providers.dart';

class PlayerDetailPage extends ConsumerWidget {
  final String playerId;

  const PlayerDetailPage({super.key, required this.playerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playersAsync = ref.watch(playerListProvider);
    final teamsAsync = ref.watch(teamListProvider);
    final activeTeamIdAsync = ref.watch(
      activeTeamIdForPlayerProvider(playerId),
    );

    return playersAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Jugador')),
            body: SBLoading(),
          ),
      error:
          (e, _) => SBScaffold(
            appBar: SBAppBar(
              title: const Text('Jugador'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: SBEmptyState(
              icon: Icons.error_outline,
              message: 'Error al cargar jugador: $e',
              actionLabel: 'Reintentar',
              onAction: () => ref.invalidate(playerListProvider),
            ),
          ),
      data: (players) {
        final player = players.where((p) => p.id == playerId).firstOrNull;
        if (player == null) {
          return SBScaffold(
            appBar: SBAppBar(
              title: const Text('Jugador'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: const SBEmptyState(
              icon: Icons.person_off_outlined,
              message: 'Jugador no encontrado',
            ),
          );
        }

        final teams = teamsAsync.valueOrNull ?? [];
        final activeTeamId = activeTeamIdAsync.valueOrNull;
        final team = teams.where((item) => item.id == activeTeamId).firstOrNull;

        return SBScaffold(
          appBar: SBAppBar(
            title: Text(player.person.fullName),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/jugadores/$playerId/editar'),
              ),
            ],
          ),
          body: ListView(
            children: [
              SBCard(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        player.number?.toString() ?? '?',
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      player.person.fullName,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    if (player.position != null)
                      Chip(label: Text(player.position!.displayName)),
                    if (team != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        team.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SBCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Datos Personales',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(label: 'Nombre', value: player.person.firstName),
                    _InfoRow(label: 'Apellido', value: player.person.lastName),
                    if (player.person.document != null)
                      _InfoRow(
                        label: 'Documento',
                        value: player.person.document!,
                      ),
                    if (player.person.nationality != null)
                      _InfoRow(
                        label: 'Nacionalidad',
                        value: player.person.nationality!,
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
                      'Datos Deportivos',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _InfoRow(
                      label: 'Dorsal',
                      value: player.number?.toString() ?? 'Sin asignar',
                    ),
                    _InfoRow(
                      label: 'Posición',
                      value: player.position?.displayName ?? 'Sin definir',
                    ),
                    if (player.height != null)
                      _InfoRow(
                        label: 'Altura',
                        value: '${player.height!.toStringAsFixed(0)} cm',
                      ),
                    if (player.weight != null)
                      _InfoRow(
                        label: 'Peso',
                        value: '${player.weight!.toStringAsFixed(0)} kg',
                      ),
                    if (player.dominantHand != null)
                      _InfoRow(
                        label: 'Mano dominante',
                        value: player.dominantHand!.displayName,
                      ),
                    if (player.sportsLicense != null)
                      _InfoRow(label: 'Licencia', value: player.sportsLicense!),
                    _InfoRow(label: 'Estado', value: player.status.displayName),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    SBConfirmDialog.show(
                      context,
                      title: 'Eliminar Jugador',
                      message:
                          '¿Estás seguro de eliminar a "${player.person.fullName}"? Esta acción no se puede deshacer.',
                      confirmLabel: 'Eliminar',
                      confirmColor: Colors.red,
                      onConfirm: () async {
                        await ref
                            .read(playerListProvider.notifier)
                            .deletePlayer(playerId);
                        if (context.mounted) context.pop();
                      },
                    );
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Eliminar Jugador',
                    style: TextStyle(color: Colors.red),
                  ),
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
            width: 120,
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
