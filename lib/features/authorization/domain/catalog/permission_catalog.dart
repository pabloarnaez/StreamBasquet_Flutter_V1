import '../enums/permission_action.dart';
import '../entities/permission.dart';

/// Catálogo central de permisos del sistema.
///
/// Toda operación sensible debe validarse contra un código de permiso aquí
/// definido. La matriz de autorización asocia roles → permisos.
class PermissionCatalog {
  PermissionCatalog._();

  // ── Organización y membresías ──
  static const String organizationRead = 'organization.read';
  static const String organizationUpdate = 'organization.update';
  static const String membershipRead = 'membership.read';
  static const String membershipManage = 'membership.manage';
  static const String roleRead = 'role.read';
  static const String roleManage = 'role.manage';
  static const String permissionRead = 'permission.read';
  static const String permissionManage = 'permission.manage';

  // ── Clubes, categorías y equipos ──
  static const String clubRead = 'club.read';
  static const String clubCreate = 'club.create';
  static const String clubUpdate = 'club.update';
  static const String teamRead = 'team.read';
  static const String teamCreate = 'team.create';
  static const String teamUpdate = 'team.update';

  // ── Jugadores y planteles ──
  static const String playerRead = 'player.read';
  static const String playerCreate = 'player.create';
  static const String playerUpdate = 'player.update';
  static const String rosterRead = 'roster.read';
  static const String rosterManage = 'roster.manage';

  // ── Temporadas, competiciones y partidos ──
  static const String seasonRead = 'season.read';
  static const String seasonCreate = 'season.create';
  static const String seasonUpdate = 'season.update';
  static const String matchRead = 'match.read';
  static const String matchCreate = 'match.create';
  static const String matchUpdate = 'match.update';
  static const String convocationRead = 'convocation.read';
  static const String convocationManage = 'convocation.manage';

  // ── Mesa de control y eventos en vivo ──
  static const String controlTableOperate = 'control_table.operate';
  static const String liveMatchRead = 'live_match.read';
  static const String liveMatchOperate = 'live_match.operate';
  static const String streamingManage = 'streaming.manage';

  // ── Configuración, auditoría y perfil ──
  static const String settingsRead = 'settings.read';
  static const String settingsUpdate = 'settings.update';
  static const String auditRead = 'audit.read';
  static const String profileRead = 'profile.read';
  static const String profileUpdate = 'profile.update';

  /// Lista completa del catálogo.
  static const List<Permission> all = [
    Permission(
      code: organizationRead,
      action: PermissionAction.read,
      resource: 'organization',
      description: 'Ver información de la organización',
    ),
    Permission(
      code: organizationUpdate,
      action: PermissionAction.update,
      resource: 'organization',
      description: 'Editar información de la organización',
    ),
    Permission(
      code: membershipRead,
      action: PermissionAction.read,
      resource: 'membership',
      description: 'Ver membresías de la organización',
    ),
    Permission(
      code: membershipManage,
      action: PermissionAction.manage,
      resource: 'membership',
      description: 'Gestionar membresías y accesos',
    ),
    Permission(
      code: roleRead,
      action: PermissionAction.read,
      resource: 'role',
      description: 'Ver roles',
    ),
    Permission(
      code: roleManage,
      action: PermissionAction.manage,
      resource: 'role',
      description: 'Gestionar roles',
    ),
    Permission(
      code: permissionRead,
      action: PermissionAction.read,
      resource: 'permission',
      description: 'Ver catálogo de permisos',
    ),
    Permission(
      code: permissionManage,
      action: PermissionAction.manage,
      resource: 'permission',
      description: 'Gestionar permisos',
    ),
    Permission(
      code: clubRead,
      action: PermissionAction.read,
      resource: 'club',
      description: 'Ver clubes',
    ),
    Permission(
      code: clubCreate,
      action: PermissionAction.create,
      resource: 'club',
      description: 'Crear clubes',
    ),
    Permission(
      code: clubUpdate,
      action: PermissionAction.update,
      resource: 'club',
      description: 'Editar clubes',
    ),
    Permission(
      code: teamRead,
      action: PermissionAction.read,
      resource: 'team',
      description: 'Ver equipos',
    ),
    Permission(
      code: teamCreate,
      action: PermissionAction.create,
      resource: 'team',
      description: 'Crear equipos',
    ),
    Permission(
      code: teamUpdate,
      action: PermissionAction.update,
      resource: 'team',
      description: 'Editar equipos',
    ),
    Permission(
      code: playerRead,
      action: PermissionAction.read,
      resource: 'player',
      description: 'Ver jugadores',
    ),
    Permission(
      code: playerCreate,
      action: PermissionAction.create,
      resource: 'player',
      description: 'Crear jugadores',
    ),
    Permission(
      code: playerUpdate,
      action: PermissionAction.update,
      resource: 'player',
      description: 'Editar jugadores',
    ),
    Permission(
      code: rosterRead,
      action: PermissionAction.read,
      resource: 'roster',
      description: 'Ver planteles',
    ),
    Permission(
      code: rosterManage,
      action: PermissionAction.manage,
      resource: 'roster',
      description: 'Gestionar planteles',
    ),
    Permission(
      code: seasonRead,
      action: PermissionAction.read,
      resource: 'season',
      description: 'Ver temporadas',
    ),
    Permission(
      code: seasonCreate,
      action: PermissionAction.create,
      resource: 'season',
      description: 'Crear temporadas',
    ),
    Permission(
      code: seasonUpdate,
      action: PermissionAction.update,
      resource: 'season',
      description: 'Editar temporadas',
    ),
    Permission(
      code: matchRead,
      action: PermissionAction.read,
      resource: 'match',
      description: 'Ver partidos',
    ),
    Permission(
      code: matchCreate,
      action: PermissionAction.create,
      resource: 'match',
      description: 'Crear partidos',
    ),
    Permission(
      code: matchUpdate,
      action: PermissionAction.update,
      resource: 'match',
      description: 'Editar partidos',
    ),
    Permission(
      code: convocationRead,
      action: PermissionAction.read,
      resource: 'convocation',
      description: 'Ver convocatorias',
    ),
    Permission(
      code: convocationManage,
      action: PermissionAction.manage,
      resource: 'convocation',
      description: 'Gestionar convocatorias',
    ),
    Permission(
      code: controlTableOperate,
      action: PermissionAction.manage,
      resource: 'control_table',
      description: 'Operar la mesa de control',
    ),
    Permission(
      code: liveMatchRead,
      action: PermissionAction.read,
      resource: 'live_match',
      description: 'Ver eventos en vivo',
    ),
    Permission(
      code: liveMatchOperate,
      action: PermissionAction.manage,
      resource: 'live_match',
      description: 'Registrar eventos en vivo',
    ),
    Permission(
      code: streamingManage,
      action: PermissionAction.manage,
      resource: 'streaming',
      description: 'Gestionar streaming',
    ),
    Permission(
      code: settingsRead,
      action: PermissionAction.read,
      resource: 'settings',
      description: 'Ver configuración',
    ),
    Permission(
      code: settingsUpdate,
      action: PermissionAction.update,
      resource: 'settings',
      description: 'Actualizar configuración',
    ),
    Permission(
      code: auditRead,
      action: PermissionAction.read,
      resource: 'audit',
      description: 'Ver registros de auditoría',
    ),
    Permission(
      code: profileRead,
      action: PermissionAction.read,
      resource: 'profile',
      description: 'Ver perfil propio',
    ),
    Permission(
      code: profileUpdate,
      action: PermissionAction.update,
      resource: 'profile',
      description: 'Editar perfil propio',
    ),
  ];

  static final Set<String> allCodes = {for (final p in all) p.code};

  /// Busca un permiso por código.
  static Permission? byCode(String code) {
    for (final permission in all) {
      if (permission.code == code) return permission;
    }
    return null;
  }

  /// Valida que un código exista en el catálogo.
  static bool isValid(String code) => byCode(code) != null;
}
