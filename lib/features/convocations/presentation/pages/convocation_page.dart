import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../matches/presentation/providers/match_providers.dart';
import '../../../tournaments/domain/entities/roster.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../providers/convocation_providers.dart';

class ConvocationPage extends ConsumerWidget {
  const ConvocationPage({super.key, required this.matchId});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(matchByIdProvider(matchId))
        .when(
          loading: () => const _LoadingPage(),
          error: (error, _) => _ErrorPage(error),
          data: (match) {
            if (match == null) return const _MissingPage();
            return FutureBuilder<List<Roster?>>(
              future: Future.wait([
                ref.read(
                  activeRosterByTeamAndSeasonProvider((
                    teamId: match.homeTeamId,
                    seasonId: match.seasonId,
                  )).future,
                ),
                ref.read(
                  activeRosterByTeamAndSeasonProvider((
                    teamId: match.awayTeamId,
                    seasonId: match.seasonId,
                  )).future,
                ),
              ]),
              builder: (context, snapshot) {
                final rosters = snapshot.data?.whereType<Roster>().toList();
                if (rosters == null) return const _LoadingPage();
                return SBScaffold(
                  appBar: _appBar(context, 'Convocatorias'),
                  body: ref
                      .watch(convocationsByMatchProvider(matchId))
                      .when(
                        loading:
                            () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                        error:
                            (error, _) => Center(child: Text('Error: $error')),
                        data: (calls) {
                          if (rosters.isEmpty) {
                            return const SBEmptyState(
                              message:
                                  'No hay planteles activos para este partido.',
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            itemCount: rosters.length,
                            separatorBuilder:
                                (_, _) => const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final roster = rosters[index];
                              final call =
                                  calls
                                      .where(
                                        (item) => item.rosterId == roster.id,
                                      )
                                      .firstOrNull;
                              return Card(
                                child: ListTile(
                                  title: Text(roster.name),
                                  subtitle: Text(
                                    call == null
                                        ? 'Sin convocatoria'
                                        : '${call.status.displayName} · '
                                            '${call.players.length} jugadores',
                                  ),
                                  trailing:
                                      call == null
                                          ? FilledButton(
                                            onPressed:
                                                () => _create(
                                                  context,
                                                  ref,
                                                  roster,
                                                ),
                                            child: const Text('Crear'),
                                          )
                                          : const Icon(Icons.chevron_right),
                                  onTap:
                                      call == null
                                          ? null
                                          : () => context.push(
                                            '/partidos/$matchId/convocatorias/'
                                            '${call.id}',
                                          ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                );
              },
            );
          },
        );
  }

  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    Roster roster,
  ) async {
    try {
      final call = await ref
          .read(convocationListProvider.notifier)
          .create(matchId: matchId, roster: roster);
      if (context.mounted) {
        context.push('/partidos/$matchId/convocatorias/${call.id}');
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

SBAppBar _appBar(BuildContext context, String title) => SBAppBar(
  title: Text(title),
  leading: IconButton(
    onPressed: () => context.pop(),
    icon: const Icon(Icons.arrow_back),
  ),
);

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();
  @override
  Widget build(BuildContext context) => SBScaffold(
    appBar: _appBar(context, 'Convocatorias'),
    body: const Center(child: CircularProgressIndicator()),
  );
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage(this.error);
  final Object error;
  @override
  Widget build(BuildContext context) => SBScaffold(
    appBar: _appBar(context, 'Convocatorias'),
    body: Center(child: Text('Error: $error')),
  );
}

class _MissingPage extends StatelessWidget {
  const _MissingPage();
  @override
  Widget build(BuildContext context) => SBScaffold(
    appBar: _appBar(context, 'Convocatorias'),
    body: const SBEmptyState(message: 'Partido no encontrado'),
  );
}
