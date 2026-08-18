import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/dashboard/data/datasources/memory/memory_dashboard_datasource.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_sync_status.dart';

import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';

import '../dashboard_test_helpers.dart';

void main() {
  group('MemoryDashboardDatasource (SB-024)', () {
    test('aisla datos por tenant', () async {
      final tenantA = DashboardSeedData(
        matches: [
          makeMatch(
            id: 'ma',
            tenant: 'org-a',
            scheduledAt: DateTime.utc(2026, 8, 8, 15, 0),
          ),
        ],
        activeTeams: 2,
        activePlayers: 20,
      );
      final tenantB = DashboardSeedData(
        matches: [
          makeMatch(
            id: 'mb',
            tenant: 'org-b',
            scheduledAt: DateTime.utc(2026, 8, 8, 15, 0),
          ),
        ],
        activeTeams: 5,
      );
      final source = MemoryDashboardDatasource(
        seed: {'org-a': tenantA, 'org-b': tenantB},
      );

      final matchesA = await source.matchesByOrganization('org-a');
      expect(matchesA.map((m) => m.id), ['ma']);
      expect(await source.activeTeamsByOrganization('org-b'), 5);
      expect(await source.activePlayersByOrganization('org-b'), 0);
    });

    test('modules deshabilitados devuelven datos vacíos', () async {
      final source = MemoryDashboardDatasource(
        seed: {
          'org-a': DashboardSeedData(
            matches: [
              makeMatch(
                id: 'ma',
                tenant: 'org-a',
                scheduledAt: DateTime.utc(2026, 8, 8, 15, 0),
              ),
            ],
          ),
        },
        enabledModules: const {
          'org-a': {OrganizationModule.teams},
        },
      );
      expect(await source.matchesByOrganization('org-a'), isEmpty);
      expect(await source.activeTeamsByOrganization('org-a'), 0);
    });

    test('timezone offset configurable por tenant', () {
      final source = MemoryDashboardDatasource(
        seed: {'org-a': const DashboardSeedData()},
      );
      source.setTimeZoneOffset('org-a', const Duration(hours: -3));
      expect(source.timeZoneOffset('org-a'), const Duration(hours: -3));
    });

    test('auditEntries ordenadas descendente y limitadas', () async {
      final source = MemoryDashboardDatasource(
        seed: {
          'org-a': DashboardSeedData(
            auditEntries: [
              makeAudit(
                id: 'a1',
                tenant: 'org-a',
                action: 'x',
                createdAt: DateTime.utc(2026, 8, 1),
              ),
              makeAudit(
                id: 'a2',
                tenant: 'org-a',
                action: 'y',
                createdAt: DateTime.utc(2026, 8, 9),
              ),
            ],
            syncStatus: const DashboardSyncStatus(
              value: DashboardSyncStatusValue.pending,
              pendingCount: 3,
            ),
          ),
        },
      );
      final entries = await source.auditEntriesByOrganization(
        'org-a',
        limit: 10,
      );
      expect(entries.first.id, 'a2');
      final sync = await source.syncStatusByOrganization('org-a');
      expect(sync.hasPending, isTrue);
    });

    test('modulo audit deshabilitado oculta actividad', () async {
      final source = MemoryDashboardDatasource(
        seed: {
          'org-a': DashboardSeedData(
            auditEntries: [
              makeAudit(
                id: 'a',
                tenant: 'org-a',
                action: 'x',
                createdAt: DateTime.utc(2026, 8, 1),
              ),
            ],
          ),
        },
        enabledModules: const {
          'org-a': {OrganizationModule.matches},
        },
      );
      expect(await source.auditEntriesByOrganization('org-a'), isEmpty);
    });
  });
}
