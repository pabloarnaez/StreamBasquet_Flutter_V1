import '../../../../audit/domain/entities/audit_entry.dart';
import '../../../../convocations/domain/entities/convocation.dart';
import '../../../../control_table/domain/entities/control_table_models.dart';
import '../../../../matches/domain/entities/match.dart';
import '../../../../organizations/domain/enums/organization_module.dart';
import '../../../domain/entities/dashboard_sync_status.dart';
import '../dashboard_data_source.dart';

/// Datos crudos precargados para un tenant de prueba.
class DashboardSeedData {
  const DashboardSeedData({
    this.matches = const [],
    this.teamNames = const {},
    this.controlStatus = const {},
    this.convocations = const [],
    this.syncStatus = const DashboardSyncStatus(
      value: DashboardSyncStatusValue.idle,
    ),
    this.auditEntries = const [],
    this.activeTeams = 0,
    this.activePlayers = 0,
  });

  final List<Match> matches;
  final Map<String, String> teamNames;
  final Map<String, ControlTableStatus> controlStatus;
  final List<Convocation> convocations;
  final DashboardSyncStatus syncStatus;
  final List<AuditEntry> auditEntries;
  final int activeTeams;
  final int activePlayers;
}

/// Implementación de memoria (tenant-aware) de [DashboardDataSource].
///
/// Cada consulta está aislada por tenant: un tenant nunca ve datos de otro.
/// Los módulos deshabilitados devuelven datos vacíos de forma defensiva.
class MemoryDashboardDatasource implements DashboardDataSource {
  MemoryDashboardDatasource({
    Map<String, DashboardSeedData> seed = const {},
    Map<String, Duration> timeZoneOffsets = const {},
    Map<String, Set<OrganizationModule>> enabledModules = const {},
  }) {
    for (final entry in seed.entries) {
      seedTenant(entry.key, data: entry.value);
    }
    for (final entry in timeZoneOffsets.entries) {
      _timeZoneOffsets[entry.key] = entry.value;
    }
    for (final entry in enabledModules.entries) {
      _enabledModules[entry.key] = Set.of(entry.value);
    }
  }

  final Map<String, List<Match>> _matches = {};
  final Map<String, Map<String, String>> _teamNames = {};
  final Map<String, Map<String, ControlTableStatus>> _controlStatus = {};
  final Map<String, List<Convocation>> _convocations = {};
  final Map<String, DashboardSyncStatus> _syncStatus = {};
  final Map<String, List<AuditEntry>> _audit = {};
  final Map<String, int> _teams = {};
  final Map<String, int> _players = {};
  final Map<String, Duration> _timeZoneOffsets = {};
  final Map<String, Set<OrganizationModule>> _enabledModules = {};

  /// Precarga datos para [tenantId] (aislado de otros tenants).
  void seedTenant(String tenantId, {required DashboardSeedData data}) {
    _matches[tenantId] = List.of(data.matches);
    _teamNames[tenantId] = Map.of(data.teamNames);
    _controlStatus[tenantId] = Map.of(data.controlStatus);
    _convocations[tenantId] = List.of(data.convocations);
    _syncStatus[tenantId] = data.syncStatus;
    _audit[tenantId] = List.of(data.auditEntries);
    _teams[tenantId] = data.activeTeams;
    _players[tenantId] = data.activePlayers;
  }

  void setTimeZoneOffset(String tenantId, Duration offset) {
    _timeZoneOffsets[tenantId] = offset;
  }

  void setEnabledModules(String tenantId, Set<OrganizationModule> modules) {
    _enabledModules[tenantId] = Set.of(modules);
  }

  @override
  Duration timeZoneOffset(String organizationId) =>
      _timeZoneOffsets[organizationId] ?? Duration.zero;

  @override
  Set<OrganizationModule> enabledModules(String organizationId) =>
      _enabledModules[organizationId] ?? OrganizationModule.values.toSet();

  bool _moduleEnabled(String tenant, OrganizationModule module) =>
      enabledModules(tenant).contains(module);

  @override
  Future<List<Match>> matchesByOrganization(String organizationId) async {
    if (!_moduleEnabled(organizationId, OrganizationModule.matches)) {
      return const [];
    }
    return List.of(_matches[organizationId] ?? const []);
  }

  @override
  Future<Map<String, String>> teamNamesByOrganization(
    String organizationId,
  ) async {
    return Map.of(_teamNames[organizationId] ?? const {});
  }

  @override
  Future<Map<String, ControlTableStatus>> controlStatusByMatch(
    String organizationId,
  ) async {
    if (!_moduleEnabled(organizationId, OrganizationModule.controlTable)) {
      return const {};
    }
    return Map.of(_controlStatus[organizationId] ?? const {});
  }

  @override
  Future<List<Convocation>> convocationsByOrganization(
    String organizationId,
  ) async {
    if (!_moduleEnabled(organizationId, OrganizationModule.convocations)) {
      return const [];
    }
    return List.of(_convocations[organizationId] ?? const []);
  }

  @override
  Future<DashboardSyncStatus> syncStatusByOrganization(
    String organizationId,
  ) async {
    if (!_moduleEnabled(organizationId, OrganizationModule.liveStreaming) &&
        !_moduleEnabled(organizationId, OrganizationModule.liveFeed)) {
      return const DashboardSyncStatus(value: DashboardSyncStatusValue.idle);
    }
    return _syncStatus[organizationId] ??
        const DashboardSyncStatus(value: DashboardSyncStatusValue.idle);
  }

  @override
  Future<List<AuditEntry>> auditEntriesByOrganization(
    String organizationId, {
    int limit = 10,
  }) async {
    if (!_moduleEnabled(organizationId, OrganizationModule.audit)) {
      return const [];
    }
    final entries = List.of(_audit[organizationId] ?? const <AuditEntry>[])
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries.take(limit).toList();
  }

  @override
  Future<int> activeTeamsByOrganization(String organizationId) async {
    if (!_moduleEnabled(organizationId, OrganizationModule.teams)) return 0;
    return _teams[organizationId] ?? 0;
  }

  @override
  Future<int> activePlayersByOrganization(String organizationId) async {
    if (!_moduleEnabled(organizationId, OrganizationModule.players)) return 0;
    return _players[organizationId] ?? 0;
  }
}
