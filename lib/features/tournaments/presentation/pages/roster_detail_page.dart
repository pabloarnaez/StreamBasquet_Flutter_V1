import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../authorization/application/providers/authorization_providers.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/dialog/sb_confirm_dialog.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../players/domain/entities/player.dart';
import '../../../players/presentation/providers/player_providers.dart';
import '../../domain/entities/roster.dart';
import '../../domain/entities/roster_membership.dart';
import '../../domain/enums/roster_membership_status.dart';
import '../../domain/enums/roster_status.dart';
import '../providers/tournament_providers.dart';
import '../widgets/roster_member_form.dart';

class RosterDetailPage extends ConsumerWidget {
  final String clubId;
  final String categoryId;
  final String teamId;
  final String rosterId;

  const RosterDetailPage({
    super.key,
    required this.clubId,
    required this.categoryId,
    required this.teamId,
    required this.rosterId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rostersAsync = ref.watch(rosterListProvider);
    final seasonsAsync = ref.watch(seasonListProvider);
    final membersAsync = ref.watch(rosterMembersProvider(rosterId));
    final availablePlayersAsync = ref.watch(
      availablePlayersForRosterProvider(rosterId),
    );
    final playersAsync = ref.watch(playerListProvider);

    return rostersAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Detalle del Plantel')),
            body: Center(child: CircularProgressIndicator()),
          ),
      error: (e, _) => _errorScaffold(context, 'Error: $e'),
      data: (rosters) {
        final roster = rosters.where((r) => r.id == rosterId).firstOrNull;
        if (roster == null)
          return _errorScaffold(context, 'Plantel no encontrado');

        return SBScaffold(
          appBar: SBAppBar(
            title: Text(roster.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              if (roster.status.name == 'draft' ||
                  roster.status.name == 'active')
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed:
                      () => context.push(
                        '/clubes/$clubId/categorias/$categoryId/equipos/$teamId/planteles/$rosterId/editar',
                      ),
                ),
              if (!roster.isLocked)
                PopupMenuButton<RosterStatus>(
                  tooltip: 'Cambiar estado',
                  onSelected: (status) async {
                    try {
                      await ref
                          .read(rosterListProvider.notifier)
                          .updateRoster(
                            roster.copyWith(
                              status: status,
                              isActive: false,
                              updatedAt: DateTime.now(),
                            ),
                          );
                    } catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $error')),
                        );
                      }
                    }
                  },
                  itemBuilder:
                      (_) => const [
                        PopupMenuItem(
                          value: RosterStatus.closed,
                          child: Text('Cerrar plantel'),
                        ),
                        PopupMenuItem(
                          value: RosterStatus.archived,
                          child: Text('Archivar plantel'),
                        ),
                      ],
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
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
                    _InfoRow(label: 'Nombre', value: roster.name),
                    _InfoRow(label: 'Estado', value: roster.status.displayName),
                    seasonsAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                      data: (seasons) {
                        final season =
                            seasons
                                .where((s) => s.id == roster.seasonId)
                                .firstOrNull;
                        return _InfoRow(
                          label: 'Temporada',
                          value: season?.name ?? roster.seasonId,
                        );
                      },
                    ),
                    _InfoRow(
                      label: 'Activo',
                      value: roster.isActive ? 'Sí' : 'No',
                    ),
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
                  if (roster.status.name == 'draft' ||
                      roster.status.name == 'active')
                    TextButton.icon(
                      onPressed:
                          () => _showAddMemberSheet(
                            context,
                            ref,
                            roster.id,
                            availablePlayersAsync,
                            membersAsync,
                          ),
                      icon: const Icon(Icons.person_add, size: 18),
                      label: const Text('Agregar'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              membersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
                data: (members) {
                  if (members.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: Text(
                          'No hay jugadores en este plantel',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                      ),
                    );
                  }
                  final activeMembers =
                      members
                          .where(
                            (m) => m.status == RosterMembershipStatus.active,
                          )
                          .toList();
                  final historicalMembers =
                      members
                          .where(
                            (m) => m.status != RosterMembershipStatus.active,
                          )
                          .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (activeMembers.isNotEmpty) ...[
                        Text(
                          'Activos (${activeMembers.length})',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...activeMembers.map(
                          (m) => _memberCard(
                            context,
                            ref,
                            m,
                            playersAsync,
                            roster,
                          ),
                        ),
                      ],
                      if (historicalMembers.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Historial',
                          style: Theme.of(
                            context,
                          ).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...historicalMembers.map(
                          (m) => _memberCard(
                            context,
                            ref,
                            m,
                            playersAsync,
                            roster,
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _memberCard(
    BuildContext context,
    WidgetRef ref,
    RosterMembership member,
    AsyncValue<List<Player>> playersAsync,
    Roster roster,
  ) {
    final player =
        playersAsync.valueOrNull
            ?.where((p) => p.id == member.playerId)
            .firstOrNull;
    final canEdit = !roster.isLocked && member.isCurrent;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: SBCard(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              member.shirtNumber?.toString() ?? '?',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(player?.person.fullName ?? member.playerId),
          subtitle: Text(member.status.displayName),
          trailing:
              canEdit
                  ? PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit_shirt') {
                        _showEditShirtDialog(context, ref, member);
                      } else if (value == 'remove') {
                        _showRemoveConfirm(context, ref, member);
                      }
                    },
                    itemBuilder:
                        (_) => [
                          const PopupMenuItem(
                            value: 'edit_shirt',
                            child: Text('Cambiar dorsal'),
                          ),
                          const PopupMenuItem(
                            value: 'remove',
                            child: Text('Quitar del plantel'),
                          ),
                        ],
                  )
                  : null,
        ),
      ),
    );
  }

  void _showAddMemberSheet(
    BuildContext context,
    WidgetRef ref,
    String rosterId,
    AsyncValue<List<Player>> availablePlayersAsync,
    AsyncValue<List<RosterMembership>> membersAsync,
  ) {
    final existingMembers = membersAsync.valueOrNull ?? [];
    final existingShirtNumbers =
        existingMembers
            .where((m) => m.shirtNumber != null)
            .map((m) => m.shirtNumber!)
            .toList();
    final availablePlayers = availablePlayersAsync.valueOrNull ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder:
          (_) => SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: RosterMemberForm(
              organizationId:
                  ref.read(activeOrganizationIdProvider) ??
                  (throw StateError('Tenant activo requerido.')),
              availablePlayers: availablePlayers,
              existingShirtNumbers: existingShirtNumbers,
              onSaved: (membership) async {
                final toCreate = membership.copyWith(rosterId: rosterId);
                try {
                  await ref
                      .read(rosterMembershipListProvider.notifier)
                      .createMembership(toCreate);
                  if (context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Jugador agregado al plantel'),
                      ),
                    );
                  }
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $error')));
                  }
                }
              },
            ),
          ),
    );
  }

  void _showEditShirtDialog(
    BuildContext context,
    WidgetRef ref,
    RosterMembership member,
  ) {
    final controller = TextEditingController(
      text: member.shirtNumber?.toString() ?? '',
    );
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text('Cambiar dorsal'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Nuevo dorsal'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () async {
                  final number = int.tryParse(controller.text);
                  try {
                    await ref
                        .read(rosterMembershipListProvider.notifier)
                        .updateMembership(member.copyWith(shirtNumber: number));
                    if (context.mounted) Navigator.of(context).pop();
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Error: $error')));
                    }
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
    );
  }

  void _showRemoveConfirm(
    BuildContext context,
    WidgetRef ref,
    RosterMembership member,
  ) {
    SBConfirmDialog.show(
      context,
      title: 'Quitar del plantel',
      message: '¿Estás seguro de quitar a este jugador del plantel?',
      confirmLabel: 'Quitar',
      confirmColor: Colors.red,
      onConfirm: () async {
        await ref
            .read(rosterMembershipListProvider.notifier)
            .releaseMembership(member.id);
      },
    );
  }

  Widget _errorScaffold(BuildContext context, String message) {
    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Detalle del Plantel'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(child: Text(message)),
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
