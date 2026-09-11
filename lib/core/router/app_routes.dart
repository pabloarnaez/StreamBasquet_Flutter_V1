class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String designSystem = '/internal/design-system';

  static const String inicio = '/inicio';
  static const String clubes = '/clubes';
  static const String equipos = '/equipos';
  static const String partidos = '/partidos';
  static const String enVivo = '/en-vivo';
  static const String perfil = '/perfil';

  static const String forgotPassword = '/forgot-password';
  static const String sessionExpired = '/session-expired';
  static const String forbidden = '/forbidden';
  static const String organizationAccessRequired =
      '/organization-access-required';
  static const String configurationError = '/configuration-error';

  // ── Organizaciones (multi-tenant) ──
  static const String organizations = '/organizations';
  static const String organizationNew = '/organizations/new';
  static const String organizationSettings = '/organizations/settings';
  static const String organizationArchived = '/organizations/archived';
  static const String organizationDenied = '/organizations/denied';

  static const String clubNew = '/clubes/new';
  static const String clubDetail = '/clubes/:id';
  static const String clubEdit = '/clubes/:id/edit';

  static const String categoryNew = '/clubes/:clubId/categorias/new';
  static const String categoryDetail = '/clubes/:clubId/categorias/:categoryId';
  static const String categoryEdit =
      '/clubes/:clubId/categorias/:categoryId/edit';

  static const String players = '/jugadores';
  static const String playerNew = '/jugadores/nuevo';
  static const String playerDetail = '/jugadores/:id';
  static const String playerEdit = '/jugadores/:id/editar';
  static const String matchNew = '/partidos/nuevo';
  static const String matchDetail = '/partidos/:matchId';
  static const String matchEdit = '/partidos/:matchId/editar';
  static const String convocations = '/partidos/:matchId/convocatorias';
  static const String convocationDetail =
      '/partidos/:matchId/convocatorias/:convocationId';
  static const String streaming = '/streaming/:id';
  static const String settings = '/configuracion';

  // ── Temporadas ──
  static const String seasons = '/temporadas';
  static const String seasonNew = '/temporadas/nueva';
  static const String seasonDetail = '/temporadas/:seasonId';
  static const String seasonEdit = '/temporadas/:seasonId/editar';

  // ── Planteles (Rosters) ──
  static const String rosters =
      '/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles';
  static const String rosterNew =
      '/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/nuevo';
  static const String rosterDetail =
      '/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/:rosterId';
  static const String rosterEdit =
      '/clubes/:clubId/categorias/:categoryId/equipos/:teamId/planteles/:rosterId/editar';
}
