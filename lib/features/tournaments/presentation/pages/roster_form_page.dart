import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../providers/tournament_providers.dart';
import '../widgets/roster_form.dart';

class RosterFormPage extends ConsumerWidget {
  final String? rosterId;
  final String clubId;
  final String categoryId;
  final String teamId;

  const RosterFormPage({
    super.key,
    this.rosterId,
    required this.clubId,
    required this.categoryId,
    required this.teamId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rostersAsync = ref.watch(rosterListProvider);
    final seasonsAsync = ref.watch(seasonListProvider);

    return seasonsAsync.when(
      loading:
          () => const SBScaffold(
            appBar: SBAppBar(title: Text('Cargando...')),
            body: Center(child: CircularProgressIndicator()),
          ),
      error: (e, _) => _errorScaffold(context, 'Error: $e'),
      data: (seasons) {
        return rostersAsync.when(
          loading:
              () => const SBScaffold(
                appBar: SBAppBar(title: Text('Cargando...')),
                body: Center(child: CircularProgressIndicator()),
              ),
          error: (e, _) => _errorScaffold(context, 'Error: $e'),
          data: (rosters) {
            final existing =
                rosterId != null
                    ? rosters.where((r) => r.id == rosterId).firstOrNull
                    : null;
            return SBScaffold(
              appBar: SBAppBar(
                title: Text(
                  existing != null ? 'Editar Plantel' : 'Nuevo Plantel',
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.pop(),
                ),
              ),
              body: RosterForm(
                organizationId:
                    ref.watch(activeOrganizationIdProvider) ??
                    (throw StateError('Tenant activo requerido.')),
                roster: existing,
                seasons: seasons,
                preselectedTeamId: teamId,
                onSaved: (roster) async {
                  try {
                    final rosterToSave = roster.copyWith(teamId: teamId);
                    if (existing != null) {
                      await ref
                          .read(rosterListProvider.notifier)
                          .updateRoster(rosterToSave);
                    } else {
                      await ref
                          .read(rosterListProvider.notifier)
                          .createRoster(rosterToSave);
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            existing != null
                                ? 'Plantel actualizado'
                                : 'Plantel creado',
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
      },
    );
  }

  Widget _errorScaffold(BuildContext context, String message) {
    return SBScaffold(
      appBar: SBAppBar(
        title: const Text('Error'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Center(child: Text(message)),
    );
  }
}
