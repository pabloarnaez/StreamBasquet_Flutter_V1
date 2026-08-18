import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authorization/domain/catalog/permission_catalog.dart';
import 'package:stream_basquet/features/authorization/domain/catalog/role_catalog.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/dashboard/application/services/dashboard_aggregation_service.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_alert.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_match_summary.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_section_state.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_sync_status.dart';
import 'package:stream_basquet/features/matches/domain/enums/match_status.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';

import '../dashboard_test_helpers.dart';

void main() {
  const service = DashboardAggregationService();
  const tenant = 'org-a';
  final nowUtc = DateTime.utc(2026, 8, 8, 15, 0);
  const offset = Duration.zero;
  final allModules = OrganizationModule.values.toSet();

  const orgAdminPermissions = {
    PermissionCatalog.matchRead,
    PermissionCatalog.convocationManage,
    PermissionCatalog.teamRead,
    PermissionCatalog.playerRead,
    PermissionCatalog.auditRead,
    PermissionCatalog.settingsRead,
  };

  const idleSync = DashboardSyncStatus(value: DashboardSyncStatusValue.idle);

  group('DashboardAggregationService (SB-024)', () {
    test('partidos de hoy y próximos se ordenan cronológicamente', () {
      final today = makeMatch(
        id: 'm-today',
        tenant: tenant,
        scheduledAt: nowUtc,
      );
      final tomorrow = makeMatch(
        id: 'm-tmrw',
        tenant: tenant,
        scheduledAt: nowUtc.add(const Duration(days: 1)),
      );
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: allModules,
        teamNames: const {'team-home': 'Local', 'team-away': 'Visitante'},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 3,
        activePlayers: 40,
        sectionErrors: const {},
        matches: [tomorrow, today],
        permissions: orgAdminPermissions,
        roleCodes: const {SystemRoleCode.organizationAdmin},
      );
      expect(snapshot.todayMatches.length, 1);
      expect(snapshot.todayMatches.first.matchId, 'm-today');
      expect(snapshot.upcomingMatches.length, 1);
      expect(snapshot.upcomingMatches.first.matchId, 'm-tmrw');
    });

    test('timezone del tenant desplaza qué días cuentan como hoy', () {
      final cross = makeMatch(
        id: 'm-cross',
        tenant: tenant,
        scheduledAt: DateTime.utc(2026, 8, 9, 0, 30),
      );
      // Con offset -3h, el 09 00:30 UTC corresponde al 08 a las 21:30 local:
      // sigue contando como "hoy".
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: const Duration(hours: -3),
        enabledModules: allModules,
        teamNames: const {},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: [cross],
        permissions: orgAdminPermissions,
        roleCodes: const {SystemRoleCode.organizationAdmin},
      );
      expect(snapshot.todayMatches.map((m) => m.matchId), contains('m-cross'));
      expect(snapshot.tenantId, tenant);
    });

    test('aislamiento de tenant: datos de otro tenant no contaminan', () {
      final otherTenantMatch = makeMatch(
        id: 'm-other',
        tenant: 'org-b',
        scheduledAt: nowUtc,
      );
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: allModules,
        teamNames: const {},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: [otherTenantMatch],
        permissions: orgAdminPermissions,
        roleCodes: const {SystemRoleCode.organizationAdmin},
      );
      expect(snapshot.todayMatches, isEmpty);
      expect(snapshot.tenantId, tenant);
    });

    test('módulos deshabilitados marcan secciones disabled y no agregan', () {
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: const {}, // ningún módulo
        teamNames: const {},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: const [],
        permissions: const {},
        roleCodes: const {},
      );
      expect(
        snapshot.sectionState(DashboardSection.todayMatches).isDisabled,
        isTrue,
      );
      expect(
        snapshot.sectionState(DashboardSection.controlTable).isDisabled,
        isTrue,
      );
      expect(snapshot.metrics, isEmpty);
      expect(snapshot.quickActions, isEmpty);
    });

    test('actividad reciente solo visible con permiso audit.read', () {
      final audit = [
        makeAudit(
          id: 'a1',
          tenant: tenant,
          action: 'match.create',
          createdAt: nowUtc,
        ),
      ];
      final denied = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: allModules,
        teamNames: const {},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: audit,
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: const [],
        permissions: const {},
        roleCodes: const {SystemRoleCode.viewer},
      );
      expect(denied.recentActivity, isEmpty);
      expect(denied.sectionState(DashboardSection.activity).isDisabled, isTrue);

      final granted = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: allModules,
        teamNames: const {},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: audit,
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: const [],
        permissions: {PermissionCatalog.auditRead},
        roleCodes: const {SystemRoleCode.organizationAdmin},
      );
      expect(granted.recentActivity.length, 1);
    });

    test('accesos rápidos filtrados por rol y módulo', () {
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: const {OrganizationModule.matches},
        teamNames: const {},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: const [],
        permissions: orgAdminPermissions,
        roleCodes: const {SystemRoleCode.competitionAdmin},
      );
      final ids = snapshot.quickActions.map((a) => a.id).toList();
      expect(ids, isNotEmpty);
      // partidos está dentro del catálogo para competitionAdmin con matches.
      expect(ids, contains('quick.partidos'));
    });

    test('alertas derivadas: convocatorias pendientes', () {
      final match = makeMatch(id: 'm1', tenant: tenant, scheduledAt: nowUtc);
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: allModules,
        teamNames: const {'team-home': 'A', 'team-away': 'B'},
        controlStatus: const {},
        convocations: const [], // sin convocatorias → pendientes
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: [match],
        permissions: orgAdminPermissions,
        roleCodes: const {SystemRoleCode.organizationAdmin},
      );
      final types = snapshot.alerts.map((a) => a.type).toList();
      expect(types, contains(DashboardAlertType.missingConvocations));
    });

    test('errores parciales generan alerta y no bloquean métricas', () {
      final match = makeMatch(id: 'm1', tenant: tenant, scheduledAt: nowUtc);
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: allModules,
        teamNames: const {},
        controlStatus: const {},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 5,
        activePlayers: 40,
        sectionErrors: const {DashboardSection.syncStatus: 'boom'},
        matches: [match],
        permissions: orgAdminPermissions,
        roleCodes: const {SystemRoleCode.organizationAdmin},
      );
      expect(snapshot.hasAnySectionError, isTrue);
      expect(
        snapshot.alerts.map((a) => a.type),
        contains(DashboardAlertType.incompleteData),
      );
      // Aún así las métricas se resuelven.
      expect(snapshot.metrics, isNotEmpty);
      expect(snapshot.todayMatches, isNotEmpty);
    });

    test('estado de Mesa consolidado considera el partido priority', () {
      final running = makeMatch(
        id: 'run',
        tenant: tenant,
        scheduledAt: nowUtc,
        status: MatchStatus.inProgress,
      );
      final snapshot = service.build(
        tenantId: tenant,
        nowUtc: nowUtc,
        tenantOffset: offset,
        enabledModules: allModules,
        teamNames: const {},
        controlStatus: const {'run': ControlTableStatus.running},
        convocations: const [],
        syncStatus: idleSync,
        auditEntries: const [],
        activeTeams: 0,
        activePlayers: 0,
        sectionErrors: const {},
        matches: [running],
        permissions: orgAdminPermissions,
        roleCodes: const {SystemRoleCode.organizationAdmin},
      );
      expect(snapshot.controlTable.value, DashboardControlState.running);
      expect(snapshot.controlTable.affectedMatchIds, contains('run'));
    });
  });
}
