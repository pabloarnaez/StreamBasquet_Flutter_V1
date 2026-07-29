import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/dialog/sb_confirm_dialog.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../providers/club_providers.dart';

class TeamDetailPage extends ConsumerWidget {
  const TeamDetailPage({
    super.key,
    required this.clubId,
    required this.categoryId,
    required this.teamId,
  });

  final String clubId;
  final String categoryId;
  final String teamId;

  String get _rostersPath =>
      '/clubes/$clubId/categorias/$categoryId/equipos/$teamId/planteles';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(teamListProvider);
    final clubs = ref.watch(clubListProvider).valueOrNull ?? [];
    final categories = ref.watch(categoryListProvider).valueOrNull ?? [];
    final rostersAsync = ref.watch(rostersByTeamProvider(teamId));

    return teamsAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Detalle del Equipo')),
            body: Center(child: CircularProgressIndicator()),
          ),
      error: (error, _) => _messageScaffold(context, 'Error: $error'),
      data: (teams) {
        final team = teams.where((item) => item.id == teamId).firstOrNull;
        if (team == null) {
          return _messageScaffold(context, 'Equipo no encontrado');
        }
        final club = clubs.where((item) => item.id == clubId).firstOrNull;
        final resolvedCategoryId = team.categoryId ?? categoryId;
        final category =
            categories
                .where((item) => item.id == resolvedCategoryId)
                .firstOrNull;

        return SBScaffold(
          appBar: SBAppBar(
            title: Text(team.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                tooltip: 'Editar equipo',
                icon: const Icon(Icons.edit),
                onPressed:
                    () => context.push(
                      '/clubes/$clubId/categorias/$resolvedCategoryId/'
                      'equipos/$teamId/edit',
                    ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              SBCard(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.people_alt,
                        size: 36,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      team.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (team.shortName != null) Text(team.shortName!),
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
                    _InfoRow(label: 'Club', value: club?.name ?? 'Sin club'),
                    _InfoRow(
                      label: 'Categoría',
                      value: category?.name ?? resolvedCategoryId,
                    ),
                    if (team.branch != null)
                      _InfoRow(label: 'Rama', value: team.branch!),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Planteles',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('$_rostersPath/nuevo'),
                    icon: const Icon(Icons.add),
                    label: const Text('Crear'),
                  ),
                ],
              ),
              rostersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Text('Error: $error'),
                data: (rosters) {
                  if (rosters.isEmpty) {
                    return SBCard(
                      child: InkWell(
                        onTap: () => context.push('$_rostersPath/nuevo'),
                        child: const ListTile(
                          leading: Icon(Icons.groups_outlined),
                          title: Text('No hay planteles'),
                          subtitle: Text('Tocá para crear el primero.'),
                          trailing: Icon(Icons.add),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      ...rosters
                          .take(3)
                          .map(
                            (roster) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: SBCard(
                                child: InkWell(
                                  onTap:
                                      () => context.push(
                                        '$_rostersPath/${roster.id}',
                                      ),
                                  child: ListTile(
                                    leading: const Icon(Icons.groups),
                                    title: Text(roster.name),
                                    subtitle: Text(roster.status.displayName),
                                    trailing: const Icon(Icons.chevron_right),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => context.push(_rostersPath),
                          child: Text('Ver todos (${rosters.length})'),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed:
                    () => SBConfirmDialog.show(
                      context,
                      title: 'Eliminar Equipo',
                      message:
                          '¿Estás seguro de eliminar "${team.name}"? Esta acción '
                          'no se puede deshacer.',
                      confirmLabel: 'Eliminar',
                      confirmColor: Colors.red,
                      onConfirm: () async {
                        await ref
                            .read(teamListProvider.notifier)
                            .deleteTeam(teamId);
                        if (context.mounted) context.pop();
                      },
                    ),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  'Eliminar Equipo',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  SBScaffold _messageScaffold(BuildContext context, String message) {
    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Detalle del Equipo'),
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
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
