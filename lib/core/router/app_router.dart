import 'package:go_router/go_router.dart';

import '../../features/authentication/application/controllers/auth_controller.dart';
import '../../features/authentication/presentation/pages/configuration_error_page.dart';
import '../../features/authentication/presentation/pages/forgot_password_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/session_expired_page.dart';
import '../../features/authorization/application/providers/authorization_providers.dart';
import '../../features/authorization/presentation/pages/forbidden_page.dart';
import '../../features/authorization/presentation/pages/organization_access_required_page.dart';
import '../design_system/catalog/design_system_catalog_page.dart';
import '../../features/clubs/presentation/pages/category_detail_page.dart';
import '../../features/clubs/presentation/pages/category_form_page.dart';
import '../../features/clubs/presentation/pages/club_detail_page.dart';
import '../../features/clubs/presentation/pages/club_form_page.dart';
import '../../features/clubs/presentation/pages/clubes_page.dart';
import '../../features/clubs/presentation/pages/team_detail_page.dart';
import '../../features/clubs/presentation/pages/team_form_page.dart';
import '../../features/convocations/presentation/pages/convocation_editor_page.dart';
import '../../features/convocations/presentation/pages/convocation_page.dart';
import '../../features/control_table/presentation/pages/control_table_page.dart';
import '../../features/dashboard/presentation/pages/institutional_dashboard_page.dart';
import '../../features/equipos/presentation/pages/equipos_page.dart';
import '../../features/home/presentation/pages/inicio_page.dart';
import '../../features/live/presentation/pages/en_vivo_page.dart';
import '../../features/live_match_events/presentation/pages/live_match_page.dart';
import '../../features/matches/presentation/pages/match_detail_page.dart';
import '../../features/matches/presentation/pages/match_form_page.dart';
import '../../features/matches/presentation/pages/match_list_page.dart';
import '../../features/organizations/presentation/pages/organization_archived_page.dart';
import '../../features/organizations/presentation/pages/organization_denied_page.dart';
import '../../features/organizations/presentation/pages/organization_form_page.dart';
import '../../features/organizations/presentation/pages/organization_settings_page.dart';
import '../../features/organizations/presentation/pages/organizations_page.dart';
import '../../features/players/presentation/pages/player_detail_page.dart';
import '../../features/players/presentation/pages/player_form_page.dart';
import '../../features/players/presentation/pages/players_page.dart';
import '../../features/profile/presentation/pages/perfil_page.dart';
import '../../features/remote_sync/presentation/pages/remote_sync_diagnostics_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/streaming/presentation/pages/streaming_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/tournaments/presentation/pages/roster_detail_page.dart';
import '../../features/tournaments/presentation/pages/roster_form_page.dart';
import '../../features/tournaments/presentation/pages/roster_list_page.dart';
import '../../features/tournaments/presentation/pages/season_detail_page.dart';
import '../../features/tournaments/presentation/pages/season_form_page.dart';
import '../../features/tournaments/presentation/pages/season_list_page.dart';
import '../../shared/widgets/navigation/app_shell.dart';
import '../../core/supabase/supabase_client.dart';
import 'app_error_page.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';
import 'router_container.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  refreshListenable: routerRefresh,
  errorBuilder: (context, state) => AppErrorPage(error: state.error),
  redirect: (context, state) {
    final authState = routerContainer.read(authControllerProvider);
    final orgState = routerContainer.read(activeOrganizationControllerProvider);
    final backendStatus = routerContainer.read(appBackendStatusProvider);
    return resolveAuthRedirect(
      authState: authState,
      orgState: orgState,
      path: state.matchedLocation,
      backendAvailable: backendStatus != AppBackendStatus.error,
    );
  },
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: AppRoutes.sessionExpired,
      builder: (context, state) => const SessionExpiredPage(),
    ),
    GoRoute(
      path: AppRoutes.forbidden,
      builder: (context, state) => const ForbiddenPage(),
    ),
    GoRoute(
      path: AppRoutes.organizationAccessRequired,
      builder: (context, state) => const OrganizationAccessRequiredPage(),
    ),
    GoRoute(
      path: AppRoutes.configurationError,
      builder: (context, state) => const ConfigurationErrorPage(),
    ),
    GoRoute(
      path: AppRoutes.organizations,
      builder: (context, state) => const OrganizationsPage(),
    ),
    GoRoute(
      path: AppRoutes.organizationNew,
      builder: (context, state) => const OrganizationFormPage(),
    ),
    GoRoute(
      path: AppRoutes.organizationSettings,
      builder: (context, state) => const OrganizationSettingsPage(),
    ),
    GoRoute(
      path: AppRoutes.organizationArchived,
      builder: (context, state) => const OrganizationArchivedPage(),
    ),
    GoRoute(
      path: AppRoutes.organizationDenied,
      builder: (context, state) => const OrganizationDeniedPage(),
    ),
    GoRoute(
      path: AppRoutes.dashboard,
      builder: (context, state) => const InstitutionalDashboardPage(),
    ),
    GoRoute(
      path: AppRoutes.designSystem,
      builder: (context, state) => const DesignSystemCatalogPage(),
    ),
    GoRoute(
      path: '/internal/remote-sync/:matchId',
      builder:
          (context, state) => RemoteSyncDiagnosticsPage(
            matchId: state.pathParameters['matchId']!,
          ),
    ),
    StatefulShellRoute.indexedStack(
      builder:
          (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.inicio,
              builder: (context, state) => const InicioPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.clubes,
              builder: (context, state) => const ClubesPage(),
              routes: [
                GoRoute(
                  path: 'new',
                  builder: (context, state) => const ClubFormPage(),
                ),
                GoRoute(
                  path: ':id',
                  builder:
                      (context, state) =>
                          ClubDetailPage(clubId: state.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder:
                          (context, state) =>
                              ClubFormPage(clubId: state.pathParameters['id']),
                    ),
                    GoRoute(
                      path: 'categorias/new',
                      builder:
                          (context, state) => CategoryFormPage(
                            clubId: state.pathParameters['id']!,
                          ),
                    ),
                    GoRoute(
                      path: 'categorias/:categoryId',
                      builder:
                          (context, state) => CategoryDetailPage(
                            clubId: state.pathParameters['id']!,
                            categoryId: state.pathParameters['categoryId']!,
                          ),
                      routes: [
                        GoRoute(
                          path: 'edit',
                          builder:
                              (context, state) => CategoryFormPage(
                                clubId: state.pathParameters['id']!,
                                categoryId: state.pathParameters['categoryId'],
                              ),
                        ),
                        GoRoute(
                          path: 'equipos/new',
                          builder:
                              (context, state) => TeamFormPage(
                                clubId: state.pathParameters['id']!,
                                categoryId: state.pathParameters['categoryId'],
                              ),
                        ),
                        GoRoute(
                          path: 'equipos/:teamId',
                          builder:
                              (context, state) => TeamDetailPage(
                                clubId: state.pathParameters['id']!,
                                categoryId: state.pathParameters['categoryId']!,
                                teamId: state.pathParameters['teamId']!,
                              ),
                          routes: [
                            GoRoute(
                              path: 'edit',
                              builder:
                                  (context, state) => TeamFormPage(
                                    clubId: state.pathParameters['id']!,
                                    categoryId:
                                        state.pathParameters['categoryId'],
                                    teamId: state.pathParameters['teamId'],
                                  ),
                            ),
                            GoRoute(
                              path: 'planteles',
                              builder:
                                  (context, state) => RosterListPage(
                                    clubId: state.pathParameters['id']!,
                                    categoryId:
                                        state.pathParameters['categoryId']!,
                                    teamId: state.pathParameters['teamId']!,
                                  ),
                              routes: [
                                GoRoute(
                                  path: 'nuevo',
                                  builder:
                                      (context, state) => RosterFormPage(
                                        clubId: state.pathParameters['id']!,
                                        categoryId:
                                            state.pathParameters['categoryId']!,
                                        teamId: state.pathParameters['teamId']!,
                                      ),
                                ),
                                GoRoute(
                                  path: ':rosterId',
                                  builder:
                                      (context, state) => RosterDetailPage(
                                        clubId: state.pathParameters['id']!,
                                        categoryId:
                                            state.pathParameters['categoryId']!,
                                        teamId: state.pathParameters['teamId']!,
                                        rosterId:
                                            state.pathParameters['rosterId']!,
                                      ),
                                  routes: [
                                    GoRoute(
                                      path: 'editar',
                                      builder:
                                          (context, state) => RosterFormPage(
                                            rosterId:
                                                state
                                                    .pathParameters['rosterId'],
                                            clubId: state.pathParameters['id']!,
                                            categoryId:
                                                state
                                                    .pathParameters['categoryId']!,
                                            teamId:
                                                state.pathParameters['teamId']!,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.equipos,
              builder: (context, state) => const EquiposPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.players,
              builder: (context, state) => const PlayersPage(),
              routes: [
                GoRoute(
                  path: 'nuevo',
                  builder: (context, state) => const PlayerFormPage(),
                ),
                GoRoute(
                  path: ':id',
                  builder:
                      (context, state) => PlayerDetailPage(
                        playerId: state.pathParameters['id']!,
                      ),
                  routes: [
                    GoRoute(
                      path: 'editar',
                      builder:
                          (context, state) => PlayerFormPage(
                            playerId: state.pathParameters['id'],
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.partidos,
              builder: (context, state) => const MatchListPage(),
              routes: [
                GoRoute(
                  path: 'nuevo',
                  builder: (context, state) => const MatchFormPage(),
                ),
                GoRoute(
                  path: ':matchId',
                  builder:
                      (context, state) => MatchDetailPage(
                        matchId: state.pathParameters['matchId']!,
                      ),
                  routes: [
                    GoRoute(
                      path: 'editar',
                      builder:
                          (context, state) => MatchFormPage(
                            matchId: state.pathParameters['matchId'],
                          ),
                    ),
                    GoRoute(
                      path: 'convocatorias',
                      builder:
                          (context, state) => ConvocationPage(
                            matchId: state.pathParameters['matchId']!,
                          ),
                      routes: [
                        GoRoute(
                          path: ':convocationId',
                          builder:
                              (context, state) => ConvocationEditorPage(
                                convocationId:
                                    state.pathParameters['convocationId']!,
                              ),
                        ),
                      ],
                    ),
                    GoRoute(
                      path: 'mesa-control',
                      builder:
                          (context, state) => ControlTablePage(
                            matchId: state.pathParameters['matchId']!,
                          ),
                    ),
                    GoRoute(
                      path: 'en-vivo',
                      builder:
                          (context, state) => LiveMatchPage(
                            matchId: state.pathParameters['matchId']!,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.seasons,
              builder: (context, state) => const SeasonListPage(),
              routes: [
                GoRoute(
                  path: 'nueva',
                  builder: (context, state) => const SeasonFormPage(),
                ),
                GoRoute(
                  path: ':seasonId',
                  builder:
                      (context, state) => SeasonDetailPage(
                        seasonId: state.pathParameters['seasonId']!,
                      ),
                  routes: [
                    GoRoute(
                      path: 'editar',
                      builder:
                          (context, state) => SeasonFormPage(
                            seasonId: state.pathParameters['seasonId'],
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.enVivo,
              builder: (context, state) => const EnVivoPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.perfil,
              builder: (context, state) => const PerfilPage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.streaming,
      builder:
          (context, state) =>
              StreamingPage(streamId: state.pathParameters['id']),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);
