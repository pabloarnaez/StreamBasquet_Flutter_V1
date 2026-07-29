import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../../matches/presentation/providers/match_providers.dart';
import '../../../tournaments/domain/entities/roster.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../domain/enums/convocation_status.dart';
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
                        loading: () => const SbLoadingIndicator(),
                        error:
                            (error, _) => SbErrorState(
                              title: 'No se pudieron cargar las convocatorias',
                              message: '$error',
                            ),
                        data: (calls) {
                          if (rosters.isEmpty) {
                            return const SbEmptyState(
                              title: 'Sin planteles activos',
                              message:
                                  'No hay planteles activos para este partido.',
                            );
                          }
                          return SbResponsiveContainer(
                            maxWidth: SbBreakpoints.desktop,
                            child: ListView.separated(
                              itemCount: rosters.length,
                              separatorBuilder:
                                  (_, _) =>
                                      const SizedBox(height: SbSpacing.sm),
                              itemBuilder: (context, index) {
                                final roster = rosters[index];
                                final call =
                                    calls
                                        .where(
                                          (item) => item.rosterId == roster.id,
                                        )
                                        .firstOrNull;
                                return SbCard(
                                  padding: EdgeInsets.zero,
                                  onTap:
                                      call == null
                                          ? null
                                          : () => context.push(
                                            '/partidos/$matchId/convocatorias/${call.id}',
                                          ),
                                  child: ListTile(
                                    title: Text(roster.name),
                                    subtitle: Text(
                                      call == null
                                          ? 'Sin convocatoria'
                                          : '${call.players.length} jugadores',
                                    ),
                                    trailing:
                                        call == null
                                            ? SbPrimaryButton(
                                              label: 'Crear',
                                              onPressed:
                                                  () => _create(
                                                    context,
                                                    ref,
                                                    roster,
                                                  ),
                                            )
                                            : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SbStatusBadge(
                                                  label:
                                                      call.status.displayName,
                                                  tone: _statusTone(
                                                    call.status,
                                                  ),
                                                ),
                                                const Icon(Icons.chevron_right),
                                              ],
                                            ),
                                  ),
                                );
                              },
                            ),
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
          .createOrGetDraft(matchId: matchId, roster: roster);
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

SbStatusTone _statusTone(ConvocationStatus status) => switch (status) {
  ConvocationStatus.confirmed => SbStatusTone.info,
  ConvocationStatus.locked => SbStatusTone.success,
  ConvocationStatus.draft => SbStatusTone.neutral,
};

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();
  @override
  Widget build(BuildContext context) => SBScaffold(
    appBar: _appBar(context, 'Convocatorias'),
    body: const SbLoadingIndicator(label: 'Cargando convocatorias'),
  );
}

class _ErrorPage extends StatelessWidget {
  const _ErrorPage(this.error);
  final Object error;
  @override
  Widget build(BuildContext context) => SBScaffold(
    appBar: _appBar(context, 'Convocatorias'),
    body: SbErrorState(
      title: 'No se pudo cargar el partido',
      message: '$error',
    ),
  );
}

class _MissingPage extends StatelessWidget {
  const _MissingPage();
  @override
  Widget build(BuildContext context) => SBScaffold(
    appBar: _appBar(context, 'Convocatorias'),
    body: const SbEmptyState(
      title: 'Partido no encontrado',
      message: 'Volvé al listado y seleccioná otro partido.',
    ),
  );
}
