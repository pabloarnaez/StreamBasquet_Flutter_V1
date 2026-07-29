import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/dialog/sb_confirm_dialog.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../providers/tournament_providers.dart';

class SeasonDetailPage extends ConsumerWidget {
  final String seasonId;

  const SeasonDetailPage({super.key, required this.seasonId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasonsAsync = ref.watch(seasonListProvider);
    final rostersAsync = ref.watch(rostersBySeasonProvider(seasonId));

    return seasonsAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Detalle de Temporada')),
            body: Center(child: CircularProgressIndicator()),
          ),
      error: (e, _) => _errorScaffold(context, 'Error: $e'),
      data: (seasons) {
        final season = seasons.where((s) => s.id == seasonId).firstOrNull;
        if (season == null)
          return _errorScaffold(context, 'Temporada no encontrada');

        return SBScaffold(
          appBar: SBAppBar(
            title: Text(season.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/temporadas/$seasonId/editar'),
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
                    Center(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.calendar_month,
                          size: 36,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Text(
                        season.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Chip(
                      label: Text(season.status.displayName),
                      backgroundColor: Colors.green.withValues(alpha: 0.15),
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
                    _InfoRow(label: 'ID', value: season.id),
                    _InfoRow(
                      label: 'Inicio',
                      value:
                          '${season.startDate.day}/${season.startDate.month}/${season.startDate.year}',
                    ),
                    _InfoRow(
                      label: 'Fin',
                      value:
                          '${season.endDate.day}/${season.endDate.month}/${season.endDate.year}',
                    ),
                    _InfoRow(label: 'Estado', value: season.status.displayName),
                    _InfoRow(
                      label: 'Activa',
                      value: season.isActive ? 'Sí' : 'No',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Planteles',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              rostersAsync.when(
                loading: () => const CircularProgressIndicator(),
                error: (e, _) => Text('Error: $e'),
                data: (rosters) {
                  if (rosters.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Center(
                        child: Text(
                          'No hay planteles en esta temporada',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).disabledColor,
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      ...rosters.map(
                        (roster) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: SBCard(
                            child: ListTile(
                              title: Text(roster.name),
                              subtitle: Text(roster.status.displayName),
                              trailing: Chip(
                                label: Text(
                                  roster.status.displayName,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    SBConfirmDialog.show(
                      context,
                      title: 'Archivar Temporada',
                      message: '¿Estás seguro de eliminar "${season.name}"?',
                      confirmLabel: 'Archivar',
                      confirmColor: Colors.red,
                      onConfirm: () async {
                        await ref
                            .read(seasonListProvider.notifier)
                            .archiveSeason(seasonId);
                        if (context.mounted) context.pop();
                      },
                    );
                  },
                  icon: const Icon(Icons.archive_outlined, color: Colors.red),
                  label: const Text(
                    'Archivar Temporada',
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

  Widget _errorScaffold(BuildContext context, String message) {
    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Detalle de Temporada'),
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
