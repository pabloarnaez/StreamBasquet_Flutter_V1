import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/dashboard/application/providers/dashboard_providers.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_activity_item.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_alert.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_match_summary.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_metric.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_quick_action.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_section_state.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_sync_status.dart';
import 'package:stream_basquet/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:stream_basquet/features/dashboard/presentation/pages/institutional_dashboard_page.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';

class _RichRepo implements DashboardRepository {
  @override
  Future<DashboardSnapshot> getDashboard(DashboardContext context) async {
    return _richSnapshot(context.tenantId);
  }

  @override
  Future<DashboardSnapshot> retrySection(
    DashboardSection section,
    DashboardContext context,
  ) async {
    return _richSnapshot(context.tenantId);
  }
}

DashboardSnapshot _richSnapshot(String tenant) {
  final sections = <DashboardSection, DashboardSectionState>{
    for (final section in DashboardSection.values)
      section: DashboardSectionState(
        section: section,
        loadState: DashboardSectionLoadState.ready,
      ),
  };
  return DashboardSnapshot(
    tenantId: tenant,
    generatedAt: DateTime.now(),
    sections: sections,
    todayMatches: [
      DashboardMatchSummary(
        matchId: 'm1',
        homeTeamName: 'Gimnasia',
        awayTeamName: 'Racing',
        venue: 'Polideportivo',
        scheduledAt: DateTime.now(),
        state: DashboardMatchState.live,
        isLive: true,
      ),
    ],
    upcomingMatches: [
      DashboardMatchSummary(
        matchId: 'm2',
        homeTeamName: 'Independiente',
        awayTeamName: 'River',
        scheduledAt: DateTime.now().add(const Duration(days: 1)),
        state: DashboardMatchState.scheduled,
      ),
    ],
    pendingConvocations: [
      DashboardMatchSummary(
        matchId: 'm1',
        homeTeamName: 'Gimnasia',
        awayTeamName: 'Racing',
        scheduledAt: DateTime.now(),
        state: DashboardMatchState.live,
      ),
    ],
    controlTable: const DashboardControlSummary(
      value: DashboardControlState.running,
      affectedMatchIds: ['m1'],
    ),
    syncStatus: const DashboardSyncStatus(
      value: DashboardSyncStatusValue.pending,
      pendingCount: 2,
    ),
    alerts: const [
      DashboardAlert(
        type: DashboardAlertType.pendingSync,
        severity: DashboardAlertSeverity.info,
        title: 'Sincronización pendiente',
      ),
    ],
    metrics: const [
      DashboardMetric(
        kind: DashboardMetricKind.todayMatches,
        label: 'Hoy',
        value: 1,
      ),
      DashboardMetric(
        kind: DashboardMetricKind.upcomingMatches,
        label: 'Próximos',
        value: 1,
      ),
      DashboardMetric(
        kind: DashboardMetricKind.activeTeams,
        label: 'Equipos',
        value: 10,
      ),
    ],
    quickActions: const [
      DashboardQuickAction(
        id: 'quick.partidos',
        label: 'Partidos',
        route: '/partidos',
      ),
    ],
    recentActivity: [
      DashboardActivityItem(
        id: 'a1',
        action: 'match.create',
        resourceType: 'match',
        createdAt: DateTime.now(),
      ),
    ],
  );
}

Widget _app(Size size, {double textScale = 1.0}) {
  return ProviderScope(
    overrides: [
      dashboardContextProvider.overrideWith(
        (ref) => DashboardContext(
          tenantId: 'org-a',
          enabledModules: OrganizationModule.values.toSet(),
          permissions: const {},
          roleCodes: const {'organization_admin'},
        ),
      ),
      dashboardRepositoryProvider.overrideWith((ref) => _RichRepo()),
    ],
    child: MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: const Scaffold(body: InstitutionalDashboardPage()),
      ),
    ),
  );
}

void main() {
  testWidgets('mobile 320 px sin overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const Size(320, 700)));
    await tester.pumpAndSettle();
    expect(find.text('Partidos de hoy'), findsOneWidget);
    expect(find.text('Alertas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet 800 px sin overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const Size(800, 1000)));
    await tester.pumpAndSettle();
    expect(find.text('Próximos partidos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop 1280 px sin overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const Size(1280, 900)));
    await tester.pumpAndSettle();
    expect(find.text('Actividad reciente'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text scaling 1.6 no produce overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(const Size(800, 1200), textScale: 1.6));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin tenant muestra estado vacío', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardContextProvider.overrideWith((ref) => null),
          dashboardRepositoryProvider.overrideWith((ref) => _RichRepo()),
        ],
        child: const MaterialApp(
          home: Scaffold(body: InstitutionalDashboardPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No hay una organización activa'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
