import '../entities/organization_settings.dart';
import '../enums/organization_module.dart';

class OrganizationModuleAccessService {
  const OrganizationModuleAccessService();

  OrganizationModule? requiredModuleForPath(String path) {
    if (path.startsWith('/clubes')) return OrganizationModule.clubs;
    if (path.startsWith('/equipos')) return OrganizationModule.teams;
    if (path.startsWith('/jugadores')) return OrganizationModule.players;
    if (path.contains('/convocatorias')) return OrganizationModule.convocations;
    if (path.contains('/mesa')) return OrganizationModule.controlTable;
    if (path.startsWith('/en-vivo')) return OrganizationModule.liveFeed;
    if (path.startsWith('/streaming/')) return OrganizationModule.liveStreaming;
    if (path.startsWith('/partidos')) return OrganizationModule.matches;
    if (path.startsWith('/temporadas')) return OrganizationModule.seasons;
    if (path.startsWith('/configuracion') ||
        path == '/organizations/settings') {
      return OrganizationModule.settings;
    }
    return null;
  }

  bool canAccess({
    required OrganizationSettings? settings,
    required OrganizationModule module,
    String? requiredPermission,
    Set<String> grantedPermissions = const {},
  }) {
    if (settings == null || !settings.isModuleEnabled(module)) return false;
    return requiredPermission == null ||
        grantedPermissions.contains(requiredPermission);
  }
}
