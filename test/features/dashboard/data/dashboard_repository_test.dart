import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/audit/domain/entities/audit_entry.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/dashboard/data/datasources/dashboard_data_source.dart';
import 'package:stream_basquet/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_section_state.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_sync_status.dart';
import 'package:stream_basquet/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:stream_basquet/features/matches/domain/entities/match.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';

import '../dashboard_test_helpers.dart';

class _FakeDataSource implements DashboardDataSource {
  _FakeDataSource({this.throwControl = false});

  bool throwControl;

  @override
  Duration timeZoneOffset(String organizationId) => Duration.zero;

  @override
  Set<OrganizationModule> enabledModules(String organizationId) =>
      OrganizationModule.values.toSet();

  @override
  Future<List<Match>> matchesByOrganization(String organizationId) async {
    return [
      makeMatch(
        id: 'm1',
        tenant: organizationId,
        scheduledAt: DateTime.utc(2026, 8, 8, 15, 0),
      ),
    ];
  }

  @override
  Future<Map<String, String>> teamNamesByOrganization(
    String organizationId,
  ) async {
    return const {'team-home': 'A', 'team-away': 'B'};
  }

  @override
  Future<Map<String, ControlTableStatus>> controlStatusByMatch(
    String organizationId,
  ) async {
    if (throwControl) throw StateError('control boom');
    return const {'m1': ControlTableStatus.ready};
  }

  @override
  Future<List<Convocation>> convocationsByOrganization(
    String organizationId,
  ) async {
    return const [];
  }

  @override
  Future<DashboardSyncStatus> syncStatusByOrganization(
    String organizationId,
  ) async {
    return const DashboardSyncStatus(value: DashboardSyncStatusValue.idle);
  }

  @override
  Future<List<AuditEntry>> auditEntriesByOrganization(
    String organizationId, {
    int limit = 10,
  }) async {
    return const [];
  }

  @override
  Future<int> activeTeamsByOrganization(String organizationId) async => 3;

  @override
  Future<int> activePlayersByOrganization(String organizationId) async => 30;
}

DashboardContext context() => DashboardContext(
  tenantId: 'org-a',
  enabledModules: OrganizationModule.values.toSet(),
  permissions: const {},
  roleCodes: const {'organization_admin'},
);

void main() {
  group('DashboardRepositoryImpl (SB-024)', () {
    DashboardRepositoryImpl repo(DashboardDataSource source) =>
        DashboardRepositoryImpl(
          dataSource: source,
          now: () => DateTime.utc(2026, 8, 8, 18, 0),
        );

    test('error parcial no bloquea el resto del snapshot', () async {
      final repository = repo(_FakeDataSource(throwControl: true));
      final snapshot = await repository.getDashboard(context());
      expect(snapshot.hasAnySectionError, isTrue);
      expect(
        snapshot.sectionState(DashboardSection.controlTable).hasError,
        isTrue,
      );
      // Aun así se resuelven los partidos del tenant.
      expect(snapshot.todayMatches, isNotEmpty);
      expect(snapshot.metrics, isNotEmpty);
    });

    test('retrySection reconstruye el snapshot', () async {
      final source = _FakeDataSource(throwControl: true);
      final repository = repo(source);
      final first = await repository.getDashboard(context());
      expect(
        first.sectionState(DashboardSection.controlTable).hasError,
        isTrue,
      );

      source.throwControl = false;
      final second = await repository.retrySection(
        DashboardSection.controlTable,
        context(),
      );
      expect(
        second.sectionState(DashboardSection.controlTable).hasError,
        isFalse,
      );
      expect(second.hasAnySectionError, isFalse);
    });

    test('el snapshot pertenece al tenant activo', () async {
      final repository = repo(_FakeDataSource());
      final snapshot = await repository.getDashboard(
        DashboardContext(
          tenantId: 'org-b',
          enabledModules: OrganizationModule.values.toSet(),
          permissions: const {},
          roleCodes: const {},
        ),
      );
      expect(snapshot.tenantId, 'org-b');
    });
  });
}
