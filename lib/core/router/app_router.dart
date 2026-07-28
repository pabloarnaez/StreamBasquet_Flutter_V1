import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/clubs/presentation/pages/clubes_page.dart';
import '../../features/equipos/presentation/pages/equipos_page.dart';
import '../../features/home/presentation/pages/inicio_page.dart';
import '../../features/live/presentation/pages/en_vivo_page.dart';
import '../../features/matches/presentation/pages/partidos_page.dart';
import '../../features/players/presentation/pages/players_page.dart';
import '../../features/profile/presentation/pages/perfil_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/streaming/presentation/pages/streaming_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../shared/widgets/navigation/app_shell.dart';
import 'app_routes.dart';

/// Application router configuration.
///
/// Configures [GoRouter] with Spanish route naming, a
/// [StatefulShellRoute.indexedStack] for the main navigation shell,
/// and standalone routes for secondary sections.
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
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
      path: AppRoutes.dashboard,
      redirect: (context, state) => AppRoutes.inicio,
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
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
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.partidos,
              builder: (context, state) => const PartidosPage(),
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
      builder: (context, state) => const StreamingPage(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);
