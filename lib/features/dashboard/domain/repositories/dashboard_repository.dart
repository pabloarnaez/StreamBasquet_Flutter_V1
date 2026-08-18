import '../../../organizations/domain/enums/organization_module.dart';
import '../entities/dashboard_section_state.dart';
import '../entities/dashboard_snapshot.dart';

/// Entrada necesaria para resolver un snapshot del dashboard.
class DashboardContext {
  const DashboardContext({
    required this.tenantId,
    required this.enabledModules,
    required this.permissions,
    required this.roleCodes,
  });

  final String tenantId;
  final Set<OrganizationModule> enabledModules;
  final Set<String> permissions;
  final Set<String> roleCodes;

  bool isModuleEnabled(OrganizationModule module) =>
      enabledModules.contains(module);
}

/// Repositorio del dashboard institucional (tenant-aware).
abstract class DashboardRepository {
  /// Resuelve el snapshot completo del dashboard para el [context] activo.
  Future<DashboardSnapshot> getDashboard(DashboardContext context);

  /// Reintenta únicamente la sección [section] fallida.
  Future<DashboardSnapshot> retrySection(
    DashboardSection section,
    DashboardContext context,
  );
}
