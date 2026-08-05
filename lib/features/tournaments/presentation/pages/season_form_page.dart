import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../providers/tournament_providers.dart';
import '../widgets/season_form.dart';

class SeasonFormPage extends ConsumerWidget {
  final String? seasonId;

  const SeasonFormPage({super.key, this.seasonId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasonsAsync = ref.watch(seasonListProvider);

    return seasonsAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Cargando...')),
            body: Center(child: CircularProgressIndicator()),
          ),
      error:
          (e, _) => SBScaffold(
            appBar: SBAppBar(
              title: const Text('Error'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            body: Center(child: Text('Error: $e')),
          ),
      data: (seasons) {
        final existing =
            seasonId != null
                ? seasons.where((s) => s.id == seasonId).firstOrNull
                : null;
        return SBScaffold(
          appBar: SBAppBar(
            title: Text(
              existing != null ? 'Editar Temporada' : 'Nueva Temporada',
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
          ),
          body: SeasonForm(
            organizationId:
                ref.watch(activeOrganizationIdProvider) ??
                (throw StateError('Tenant activo requerido.')),
            season: existing,
            onSaved: (season) async {
              try {
                if (existing != null) {
                  await ref
                      .read(seasonListProvider.notifier)
                      .updateSeason(season);
                } else {
                  await ref
                      .read(seasonListProvider.notifier)
                      .createSeason(season);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        existing != null
                            ? 'Temporada actualizada'
                            : 'Temporada creada',
                      ),
                    ),
                  );
                  context.pop();
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Error: $e')));
                }
              }
            },
          ),
        );
      },
    );
  }
}
