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
import '../providers/club_providers.dart';

class ClubesPage extends ConsumerStatefulWidget {
  const ClubesPage({super.key});

  @override
  ConsumerState<ClubesPage> createState() => _ClubesPageState();
}

class _ClubesPageState extends ConsumerState<ClubesPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clubsAsync = ref.watch(clubListProvider);
    final categoriesAsync = ref.watch(categoryListProvider);

    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Clubes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/clubes/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Buscar club...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: clubsAsync.when(
              loading: () => const SBLoading(),
              error:
                  (e, _) => SBEmptyState(
                    icon: Icons.error_outline,
                    message: 'Error al cargar clubes: $e',
                  ),
              data: (clubs) {
                if (clubs.isEmpty) {
                  return SBEmptyState(
                    icon: Icons.groups_outlined,
                    message: 'No hay clubes registrados',
                    actionLabel: 'Crear Club',
                    onAction: () => context.push('/clubes/new'),
                  );
                }
                final filtered =
                    _query.isEmpty
                        ? clubs
                        : clubs
                            .where(
                              (c) =>
                                  c.name.toLowerCase().contains(_query) ||
                                  (c.city?.toLowerCase().contains(_query) ??
                                      false) ||
                                  (c.country?.toLowerCase().contains(_query) ??
                                      false),
                            )
                            .toList();
                if (filtered.isEmpty) {
                  return const SBEmptyState(
                    icon: Icons.search_off,
                    message: 'Ningún club coincide con la búsqueda',
                  );
                }
                final allCategories = categoriesAsync.valueOrNull ?? [];
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final club = filtered[index];
                    final categoryCount =
                        allCategories.where((c) => c.clubId == club.id).length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: InkWell(
                        onTap: () => context.push('/clubes/${club.id}'),
                        borderRadius: AppRadius.medium,
                        child: SBCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                club.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                children: [
                                  if (club.city != null) ...[
                                    Icon(
                                      Icons.location_city,
                                      size: 16,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                    const SizedBox(width: AppSpacing.xxs),
                                    Text(
                                      club.city!,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                  if (club.country != null) ...[
                                    const SizedBox(width: AppSpacing.sm),
                                    Icon(
                                      Icons.public,
                                      size: 16,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                    const SizedBox(width: AppSpacing.xxs),
                                    Text(
                                      club.country!,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '$categoryCount categoría(s)',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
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
}
