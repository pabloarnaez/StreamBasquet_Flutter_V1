import '../../../authorization/domain/catalog/permission_catalog.dart';
import '../../../authorization/domain/catalog/role_catalog.dart';
import '../../../../core/router/app_routes.dart';
import '../entities/dashboard_quick_action.dart';

/// Catálogo de accesos rápidos del dashboard institucional.
///
/// Cada acción declara los roles que la ven, el permiso requerido (opcional,
/// deny-by-default) y el icono DS-001. El filtrado por módulo se realiza en
/// `DashboardAggregationService` usando la configuración del tenant.
class DashboardQuickActionCatalog {
  const DashboardQuickActionCatalog._();

  static const DashboardQuickAction todayMatches = DashboardQuickAction(
    id: 'quick.partidos.hoy',
    label: 'Partidos de hoy',
    route: AppRoutes.partidos,
    iconKey: 'match',
    requiredPermission: PermissionCatalog.matchRead,
  );

  static const DashboardQuickAction partidos = DashboardQuickAction(
    id: 'quick.partidos',
    label: 'Partidos',
    route: AppRoutes.partidos,
    iconKey: 'match',
    requiredPermission: PermissionCatalog.matchRead,
  );

  static const DashboardQuickAction temporadas = DashboardQuickAction(
    id: 'quick.temporadas',
    label: 'Temporadas',
    route: AppRoutes.seasons,
    iconKey: 'season',
    requiredPermission: PermissionCatalog.seasonRead,
  );

  static const DashboardQuickAction equipos = DashboardQuickAction(
    id: 'quick.equipos',
    label: 'Equipos',
    route: AppRoutes.equipos,
    iconKey: 'team',
    requiredPermission: PermissionCatalog.teamRead,
  );

  static const DashboardQuickAction jugadores = DashboardQuickAction(
    id: 'quick.jugadores',
    label: 'Jugadores',
    route: AppRoutes.players,
    iconKey: 'player',
    requiredPermission: PermissionCatalog.playerRead,
  );

  static const DashboardQuickAction enVivo = DashboardQuickAction(
    id: 'quick.en-vivo',
    label: 'En vivo',
    route: AppRoutes.enVivo,
    iconKey: 'live',
    requiredPermission: PermissionCatalog.liveMatchRead,
  );

  static const DashboardQuickAction administracion = DashboardQuickAction(
    id: 'quick.administracion',
    label: 'Administración',
    route: AppRoutes.organizationSettings,
    iconKey: 'settings',
    requiredPermission: PermissionCatalog.settingsRead,
  );

  static const DashboardQuickAction auditoria = DashboardQuickAction(
    id: 'quick.auditoria',
    label: 'Auditoría',
    route: AppRoutes.organizations,
    iconKey: 'audit',
    requiredPermission: PermissionCatalog.auditRead,
  );

  /// Conjunto completo de accesos rápidos disponibles.
  static const List<DashboardQuickAction> all = [
    todayMatches,
    partidos,
    temporadas,
    equipos,
    jugadores,
    enVivo,
    administracion,
    auditoria,
  ];

  /// Acciones visibles para [roleCodes] (deny-by-default si el rol no figura).
  static List<DashboardQuickAction> forRoles(Set<String> roleCodes) {
    final visible = <DashboardQuickAction>[];
    for (final action in all) {
      if (_roleSees(action.id, roleCodes)) visible.add(action);
    }
    return visible;
  }

  static bool _roleSees(String actionId, Set<String> roleCodes) {
    final roles = _rolesFor(actionId);
    if (roles.isEmpty) return true;
    return roles.any(roleCodes.contains);
  }

  static Set<String> _rolesFor(String actionId) {
    if (actionId == 'quick.auditoria') {
      return const {
        SystemRoleCode.superAdmin,
        SystemRoleCode.organizationAdmin,
      };
    }
    if (actionId == 'quick.administracion') {
      return const {
        SystemRoleCode.superAdmin,
        SystemRoleCode.organizationAdmin,
        SystemRoleCode.competitionAdmin,
      };
    }
    if (actionId == 'quick.jugadores' || actionId == 'quick.equipos') {
      return const {
        SystemRoleCode.superAdmin,
        SystemRoleCode.organizationAdmin,
        SystemRoleCode.competitionAdmin,
        SystemRoleCode.clubAdmin,
        SystemRoleCode.coach,
      };
    }
    if (actionId == 'quick.temporadas') {
      return const {
        SystemRoleCode.superAdmin,
        SystemRoleCode.organizationAdmin,
        SystemRoleCode.competitionAdmin,
        SystemRoleCode.clubAdmin,
      };
    }
    if (actionId == 'quick.en-vivo') {
      return const {
        SystemRoleCode.superAdmin,
        SystemRoleCode.organizationAdmin,
        SystemRoleCode.competitionAdmin,
        SystemRoleCode.clubAdmin,
        SystemRoleCode.coach,
        SystemRoleCode.tableOfficial,
        SystemRoleCode.viewer,
      };
    }
    return const {};
  }
}
