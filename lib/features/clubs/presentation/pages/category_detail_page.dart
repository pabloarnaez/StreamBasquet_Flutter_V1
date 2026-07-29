import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../../../shared/widgets/dialog/sb_confirm_dialog.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../providers/club_providers.dart';

class CategoryDetailPage extends ConsumerWidget {
  final String clubId;
  final String categoryId;

  const CategoryDetailPage({
    super.key,
    required this.clubId,
    required this.categoryId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoryListProvider);
    final teamsAsync = ref.watch(teamListProvider);

    return categoriesAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Categoría')),
            body: Center(child: CircularProgressIndicator()),
          ),
      error:
          (e, _) => SBScaffold(
            appBar: SBAppBar(
              title: const Text('Categoría'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: Center(child: Text('Error: $e')),
          ),
      data: (categories) {
        final category =
            categories.where((c) => c.id == categoryId).firstOrNull;
        if (category == null) {
          return SBScaffold(
            appBar: SBAppBar(
              title: const Text('Categoría'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: const Center(child: Text('Categoría no encontrada')),
          );
        }

        final categoryTeams =
            teamsAsync.valueOrNull
                ?.where((t) => t.categoryId == categoryId)
                .toList() ??
            [];

        return SBScaffold(
          appBar: SBAppBar(
            title: Text(category.name),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed:
                    () => context.push(
                      '/clubes/$clubId/categorias/$categoryId/edit',
                    ),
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
                          Icons.category,
                          size: 36,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Text(
                        category.name,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (category.gender != null)
                      Center(
                        child: Text(
                          category.gender!,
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
                    _InfoRow(label: 'ID', value: category.id),
                    if (category.gender != null)
                      _InfoRow(label: 'Género', value: category.gender!),
                    if (category.ageMin != null)
                      _InfoRow(
                        label: 'Edad mínima',
                        value: category.ageMin.toString(),
                      ),
                    if (category.ageMax != null)
                      _InfoRow(
                        label: 'Edad máxima',
                        value: category.ageMax.toString(),
                      ),
                    _InfoRow(
                      label: 'Activa',
                      value: category.isActive ? 'Sí' : 'No',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Equipos (${categoryTeams.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton.icon(
                    onPressed:
                        () => context.push(
                          '/clubes/$clubId/categorias/$categoryId/equipos/new',
                        ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (categoryTeams.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(
                    child: Text(
                      'Esta categoría no tiene equipos registrados',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
                  ),
                )
              else
                ...categoryTeams.map(
                  (team) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: InkWell(
                      onTap:
                          () => context.push(
                            '/clubes/$clubId/categorias/$categoryId/equipos/${team.id}',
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
                                    team.name,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  if (team.branch != null)
                                    Text(
                                      team.branch!,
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
                                    '/clubes/$clubId/categorias/$categoryId/equipos/${team.id}/edit',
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
                                  title: 'Eliminar Equipo',
                                  message:
                                      '¿Estás seguro de eliminar "${team.name}"?',
                                  confirmLabel: 'Eliminar',
                                  confirmColor: Colors.red,
                                  onConfirm: () async {
                                    await ref
                                        .read(teamListProvider.notifier)
                                        .deleteTeam(team.id);
                                  },
                                );
                              },
                            ),
                          ],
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
                      title: 'Eliminar Categoría',
                      message:
                          '¿Estás seguro de eliminar "${category.name}"? Esta acción no se puede deshacer.',
                      confirmLabel: 'Eliminar',
                      confirmColor: Colors.red,
                      onConfirm: () async {
                        await ref
                            .read(categoryListProvider.notifier)
                            .deleteCategory(categoryId);
                        if (context.mounted) context.pop();
                      },
                    );
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Eliminar Categoría',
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
