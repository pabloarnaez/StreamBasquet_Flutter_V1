import '../../../organizations/domain/enums/organization_module.dart';
import '../../../audit/domain/entities/audit_entry.dart';
import '../../../convocations/domain/entities/convocation.dart';
import '../../../control_table/domain/entities/control_table_models.dart';
import '../../domain/entities/dashboard_section_state.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/entities/dashboard_sync_status.dart';
import '../../../matches/domain/entities/match.dart';
import '../../application/services/dashboard_aggregation_service.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_data_source.dart';

/// Implementación del repositorio del dashboard.
///
/// Cada sección se resuelve de forma aislada: un error parcial no bloquea el
/// resto del snapshot (se registra como estado de error de esa sección). Los
/// módulos deshabilitados no se consultan en absoluto.
class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl({
    required DashboardDataSource dataSource,
    DashboardAggregationService aggregationService =
        const DashboardAggregationService(),
    DateTime Function()? now,
  }) : _dataSource = dataSource,
       _aggregation = aggregationService,
       _now = now ?? DateTime.now;

  final DashboardDataSource _dataSource;
  final DashboardAggregationService _aggregation;
  final DateTime Function() _now;

  @override
  Future<DashboardSnapshot> getDashboard(DashboardContext context) async {
    return _build(context);
  }

  @override
  Future<DashboardSnapshot> retrySection(
    DashboardSection section,
    DashboardContext context,
  ) async {
    return _build(context);
  }

  Future<DashboardSnapshot> _build(DashboardContext context) async {
    final errors = <DashboardSection, String>{};
    final tenant = context.tenantId;

    var matches = <Match>[];
    var teamNames = <String, String>{};
    if (context.isModuleEnabled(OrganizationModule.matches)) {
      try {
        matches = await _dataSource.matchesByOrganization(tenant);
      } catch (error) {
        errors[DashboardSection.todayMatches] = error.toString();
        errors[DashboardSection.upcomingMatches] = error.toString();
      }
      try {
        teamNames = await _dataSource.teamNamesByOrganization(tenant);
      } catch (_) {
        // Los nombres son cosméticos: se degrada al id del equipo.
      }
    }

    var controlStatus = <String, ControlTableStatus>{};
    if (context.isModuleEnabled(OrganizationModule.controlTable)) {
      try {
        controlStatus = await _dataSource.controlStatusByMatch(tenant);
      } catch (error) {
        errors[DashboardSection.controlTable] = error.toString();
      }
    }

    var convocations = <Convocation>[];
    if (context.isModuleEnabled(OrganizationModule.convocations)) {
      try {
        convocations = await _dataSource.convocationsByOrganization(tenant);
      } catch (error) {
        errors[DashboardSection.pendingConvocations] = error.toString();
      }
    }

    var syncStatus = const DashboardSyncStatus(
      value: DashboardSyncStatusValue.idle,
    );
    if (context.isModuleEnabled(OrganizationModule.liveStreaming) ||
        context.isModuleEnabled(OrganizationModule.liveFeed)) {
      try {
        syncStatus = await _dataSource.syncStatusByOrganization(tenant);
      } catch (error) {
        errors[DashboardSection.syncStatus] = error.toString();
      }
    }

    var auditEntries = <AuditEntry>[];
    if (context.isModuleEnabled(OrganizationModule.audit)) {
      try {
        auditEntries = await _dataSource.auditEntriesByOrganization(tenant);
      } catch (error) {
        errors[DashboardSection.activity] = error.toString();
      }
    }

    var activeTeams = 0;
    if (context.isModuleEnabled(OrganizationModule.teams)) {
      try {
        activeTeams = await _dataSource.activeTeamsByOrganization(tenant);
      } catch (error) {
        errors[DashboardSection.metrics] = error.toString();
      }
    }

    var activePlayers = 0;
    if (context.isModuleEnabled(OrganizationModule.players)) {
      try {
        activePlayers = await _dataSource.activePlayersByOrganization(tenant);
      } catch (error) {
        errors[DashboardSection.metrics] = error.toString();
      }
    }

    return _aggregation.build(
      tenantId: tenant,
      nowUtc: _now().toUtc(),
      tenantOffset: _dataSource.timeZoneOffset(tenant),
      enabledModules: context.enabledModules,
      permissions: context.permissions,
      roleCodes: context.roleCodes,
      matches: matches,
      teamNames: teamNames,
      controlStatus: controlStatus,
      convocations: convocations,
      syncStatus: syncStatus,
      auditEntries: auditEntries,
      activeTeams: activeTeams,
      activePlayers: activePlayers,
      sectionErrors: errors,
    );
  }
}
