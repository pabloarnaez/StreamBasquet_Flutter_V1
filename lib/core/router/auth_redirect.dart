import '../../features/authentication/domain/enums/auth_status.dart';
import '../../features/authentication/application/controllers/auth_state.dart';
import '../../features/authorization/application/controllers/active_organization_state.dart';
import '../../features/authorization/domain/catalog/authorization_matrix.dart';
import '../../features/authorization/domain/catalog/permission_catalog.dart';
import '../../features/authorization/domain/catalog/role_catalog.dart';
import '../../features/organizations/domain/enums/organization_access_status.dart';
import '../../features/organizations/domain/services/organization_module_access_service.dart';
import 'app_routes.dart';

/// Rutas accesibles sin autenticación.
const Set<String> publicPaths = {
  AppRoutes.splash,
  AppRoutes.login,
  AppRoutes.forgotPassword,
  AppRoutes.sessionExpired,
  AppRoutes.forbidden,
  AppRoutes.organizationAccessRequired,
};

/// Rutas de gestión de organizaciones: exigen autenticación pero no una
/// organización activa.
const Set<String> organizationPaths = {
  AppRoutes.organizations,
  AppRoutes.organizationNew,
  AppRoutes.organizationSettings,
  AppRoutes.organizationArchived,
  AppRoutes.organizationDenied,
};

/// Determina si una ruta exige una organización activa.
bool requiresOrganization(String path) {
  if (publicPaths.any((p) => p == path || path.startsWith('$p/'))) {
    return false;
  }
  if (path.startsWith('/streaming/')) return false;
  return path.startsWith(AppRoutes.inicio) ||
      path.startsWith(AppRoutes.dashboard) ||
      path.startsWith(AppRoutes.clubes) ||
      path.startsWith(AppRoutes.equipos) ||
      path.startsWith(AppRoutes.players) ||
      path.startsWith(AppRoutes.partidos) ||
      path.startsWith(AppRoutes.seasons) ||
      path.startsWith(AppRoutes.enVivo) ||
      path.startsWith(AppRoutes.perfil) ||
      path.startsWith(AppRoutes.settings);
}

/// Permiso requerido por una ruta (o `null` si solo requiere autenticación).
String? requiredPermissionFor(String path) {
  if (path.startsWith('/clubes/new')) {
    return PermissionCatalog.clubCreate;
  }
  if (path.startsWith('/clubes')) {
    return PermissionCatalog.clubRead;
  }
  if (path.startsWith('/equipos')) {
    return PermissionCatalog.teamRead;
  }
  if (path.startsWith('/jugadores/nuevo')) {
    return PermissionCatalog.playerCreate;
  }
  if (path.startsWith('/jugadores')) {
    return PermissionCatalog.playerRead;
  }
  if (path.startsWith('/partidos/nuevo')) {
    return PermissionCatalog.matchCreate;
  }
  if (path.startsWith('/partidos')) {
    return PermissionCatalog.matchRead;
  }
  if (path.startsWith('/temporadas/nueva')) {
    return PermissionCatalog.seasonCreate;
  }
  if (path.startsWith('/temporadas')) {
    return PermissionCatalog.seasonRead;
  }
  if (path.startsWith('/en-vivo')) {
    return PermissionCatalog.liveMatchRead;
  }
  if (path.startsWith('/configuracion')) {
    return PermissionCatalog.settingsRead;
  }
  if (path.startsWith('/streaming/')) {
    return PermissionCatalog.streamingManage;
  }
  if (path.startsWith('/perfil')) {
    return PermissionCatalog.profileRead;
  }
  return null;
}

/// Decide el redirect de autenticación para [path].
///
/// Función pura y testeable: recibe el estado de auth y el contexto de
/// organización activa y devuelve la ruta destino o `null` si no redirige.
/// Cuando [backendAvailable] es `false` (configuración remota ausente o
/// fallida en un entorno que la exige) solo la página de error de
/// configuración es accesible.
String? resolveAuthRedirect({
  required AuthState authState,
  required ActiveOrganizationState orgState,
  required String path,
  bool backendAvailable = true,
}) {
  final isConfigError = path == AppRoutes.configurationError;

  if (!backendAvailable && !isConfigError) {
    return AppRoutes.configurationError;
  }

  final status = authState.status;
  final isPublic = publicPaths.any((p) => p == path || path.startsWith('$p/'));

  if (isPublic || isConfigError) return null;

  switch (status) {
    case AuthStatus.unknown:
    case AuthStatus.authenticating:
    case AuthStatus.refreshing:
    case AuthStatus.signingOut:
      return null;
    case AuthStatus.unauthenticated:
    case AuthStatus.error:
      return AppRoutes.login;
    case AuthStatus.authenticated:
      break;
  }

  final isSuperAdmin = orgState.roles.any(
    (r) => r.code == SystemRoleCode.superAdmin,
  );

  final isOrganizationPath = organizationPaths.any(
    (p) => p == path || path.startsWith('$p/'),
  );

  if (isOrganizationPath) return null;

  if (requiresOrganization(path) && !isSuperAdmin) {
    if (orgState.accessStatus ==
        OrganizationAccessStatus.organizationArchived) {
      return AppRoutes.organizationArchived;
    }
    if (orgState.accessStatus == OrganizationAccessStatus.accessDenied) {
      return AppRoutes.organizationDenied;
    }
    if (!orgState.hasActiveOrganization) {
      return AppRoutes.organizationAccessRequired;
    }
  }

  final permission = requiredPermissionFor(path);
  final module = const OrganizationModuleAccessService().requiredModuleForPath(
    path,
  );
  if (module != null) {
    final granted = AuthorizationMatrix.system.permissionsForRoles(
      orgState.roles.map((r) => r.code),
    );
    final allowed = const OrganizationModuleAccessService().canAccess(
      settings: orgState.activeOrganizationSettings,
      module: module,
      requiredPermission: isSuperAdmin ? null : permission,
      grantedPermissions: granted,
    );
    if (!allowed) return AppRoutes.forbidden;
  }
  if (permission != null && !isSuperAdmin) {
    final granted = AuthorizationMatrix.system.permissionsForRoles(
      orgState.roles.map((r) => r.code),
    );
    if (!granted.contains(permission)) {
      return AppRoutes.forbidden;
    }
  }

  return null;
}
