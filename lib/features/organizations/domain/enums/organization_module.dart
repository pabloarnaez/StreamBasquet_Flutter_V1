/// Módulos funcionales que una organización puede habilitar.
enum OrganizationModule {
  /// Módulo de clubes, categorías y equipos.
  clubs,

  teams,

  /// Módulo de jugadores.
  players,

  convocations,

  controlTable,

  liveFeed,

  audit,

  /// Módulo de partidos y mesa de control.
  matches,

  /// Módulo de temporadas y planteles.
  seasons,

  /// Módulo de transmisión en vivo.
  liveStreaming,

  /// Módulo de configuración y administración.
  settings,
}

extension OrganizationModuleX on OrganizationModule {
  /// Código estable del módulo (para persistencia y permisos).
  String get code => switch (this) {
    OrganizationModule.clubs => 'clubs',
    OrganizationModule.teams => 'teams',
    OrganizationModule.players => 'players',
    OrganizationModule.convocations => 'convocations',
    OrganizationModule.controlTable => 'control_table',
    OrganizationModule.liveFeed => 'live_feed',
    OrganizationModule.audit => 'audit',
    OrganizationModule.matches => 'matches',
    OrganizationModule.seasons => 'seasons',
    OrganizationModule.liveStreaming => 'live_streaming',
    OrganizationModule.settings => 'settings',
  };
}
