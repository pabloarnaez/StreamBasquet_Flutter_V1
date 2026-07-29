import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/dialog/sb_confirm_dialog.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../providers/club_providers.dart';

class ClubDetailPage extends ConsumerWidget {
  final String clubId;

  const ClubDetailPage({super.key, required this.clubId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clubAsync = ref.watch(clubListProvider);
    final categoriesAsync = ref.watch(categoryListProvider);
    final teamsAsync = ref.watch(teamListProvider);

    return clubAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Detalle del Club')),
            body: SBLoading(),
          ),
      error:
          (e, _) => SBScaffold(
            appBar: const SBAppBar(title: Text('Detalle del Club')),
            body: Center(child: Text('Error: $e')),
          ),
      data: (clubs) {
        final club = clubs.where((c) => c.id == clubId).firstOrNull;
        if (club == null) {
          return SBScaffold(
            appBar: SBAppBar(
              title: const Text('Detalle del Club'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(child: Text('Club no encontrado')),
          );
        }

        final clubCategories =
            categoriesAsync.valueOrNull
                ?.where((c) => c.clubId == clubId)
                .toList() ??
            [];
        final allTeams = teamsAsync.valueOrNull ?? [];

        return SBScaffold(
          appBar: SBAppBar(
            title: Text(club.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/clubes/$clubId/edit'),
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
                        backgroundColor:
                            Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(
                          Icons.groups,
                          size: 36,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Text(
                        club.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (club.shortName != null)
                      Center(
                        child: Text(
                          club.shortName!,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(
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
                    _InfoRow(label: 'ID', value: club.id),
                    if (club.city != null)
                      _InfoRow(label: 'Ciudad', value: club.city!),
                    if (club.country != null)
                      _InfoRow(label: 'País', value: club.country!),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Categorías (${clubCategories.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton.icon(
                    onPressed:
                        () => context.push('/clubes/$clubId/categorias/new'),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (clubCategories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(
                    child: Text(
                      'Este club no tiene categorías registradas',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
                  ),
                )
              else
                ...clubCategories.map((category) {
                  final teamCount =
                      allTeams.where((t) => t.categoryId == category.id).length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: InkWell(
                      onTap:
                          () => context.push(
                            '/clubes/$clubId/categorias/${category.id}',
                          ),
                      borderRadius: AppRadius.medium,
                      child: SBCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.name,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    [
                                      category.gender,
                                      if (category.ageMin != null ||
                                          category.ageMax != null)
                                        '${category.ageMin ?? '?'}-${category.ageMax ?? '?'} años',
                                      '$teamCount equipo(s)',
                                    ].where((e) => e != null).join(' · '),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).disabledColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed:
                                  () => context.push(
                                    '/clubes/$clubId/categorias/${category.id}/edit',
                                  ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                SBConfirmDialog.show(
                                  context,
                                  title: 'Eliminar Categoría',
                                  message:
                                      '¿Estás seguro de eliminar "${category.name}"?',
                                  confirmLabel: 'Eliminar',
                                  confirmColor: Colors.red,
                                  onConfirm: () async {
                                    await ref
                                        .read(categoryListProvider.notifier)
                                        .deleteCategory(category.id);
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    SBConfirmDialog.show(
                      context,
                      title: 'Eliminar Club',
                      message:
                          '¿Estás seguro de eliminar "${club.name}"? Esta acción no se puede deshacer.',
                      confirmLabel: 'Eliminar',
                      confirmColor: Colors.red,
                      onConfirm: () async {
                        await ref
                            .read(clubListProvider.notifier)
                            .deleteClub(clubId);
                        if (context.mounted) context.pop();
                      },
                    );
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Eliminar Club',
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
            width: 80,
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
