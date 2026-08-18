import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../dashboard/domain/entities/dashboard_activity_item.dart';
import '../../../dashboard/domain/entities/dashboard_alert.dart';
import '../../../dashboard/domain/entities/dashboard_match_summary.dart';
import '../../../dashboard/domain/entities/dashboard_metric.dart';
import '../../../dashboard/domain/entities/dashboard_quick_action.dart';
import '../../../dashboard/domain/repositories/dashboard_repository.dart';
import '../../../organizations/domain/enums/organization_module.dart';
import '../../application/controllers/dashboard_controller.dart';
import '../../data/datasources/dashboard_data_source.dart';
import '../../data/datasources/memory/memory_dashboard_datasource.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/entities/dashboard_section_state.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/entities/dashboard_sync_status.dart';

/// Fuente de datos del dashboard (memoria como datasource local).
final dashboardDataSourceProvider = Provider<DashboardDataSource>(
  (ref) => MemoryDashboardDatasource(),
);

/// Repositorio del dashboard.
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(
    dataSource: ref.watch(dashboardDataSourceProvider),
  );
});

/// Contexto multi-tenant del dashboard (tenant + permisos + módulos + roles).
final dashboardContextProvider = Provider<DashboardContext?>((ref) {
  final org = ref.watch(activeOrganizationControllerProvider);
  final tenantId = org.activeOrganizationId;
  if (tenantId == null) return null;
  final modules =
      org.activeOrganizationSettings?.modules ?? const <OrganizationModule>{};
  final permissions = ref.watch(activePermissionsProvider);
  final roleCodes = org.roles.map((r) => r.code).toSet();
  return DashboardContext(
    tenantId: tenantId,
    enabledModules: modules,
    permissions: permissions,
    roleCodes: roleCodes,
  );
});

/// Controlador y snapshot del dashboard.
final dashboardControllerProvider =
    AutoDisposeAsyncNotifierProvider<DashboardController, DashboardSnapshot>(
      DashboardController.new,
    );

final dashboardSnapshotProvider = Provider<AsyncValue<DashboardSnapshot>>(
  (ref) => ref.watch(dashboardControllerProvider),
);

/// Secciones del snapshot (defaults seguros para loading/error).
final todayMatchesProvider = Provider<List<DashboardMatchSummary>>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.todayMatches ??
      const [],
);

final upcomingMatchesProvider = Provider<List<DashboardMatchSummary>>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.upcomingMatches ??
      const [],
);

final pendingConvocationsProvider = Provider<List<DashboardMatchSummary>>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.pendingConvocations ??
      const [],
);

final dashboardAlertsProvider = Provider<List<DashboardAlert>>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.alerts ?? const [],
);

final dashboardMetricsProvider = Provider<List<DashboardMetric>>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.metrics ?? const [],
);

final dashboardQuickActionsProvider = Provider<List<DashboardQuickAction>>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.quickActions ??
      const [],
);

final recentActivityProvider = Provider<List<DashboardActivityItem>>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.recentActivity ??
      const [],
);

final dashboardSyncStatusProvider = Provider<DashboardSyncStatus>(
  (ref) =>
      ref.watch(dashboardControllerProvider).valueOrNull?.syncStatus ??
      const DashboardSyncStatus(value: DashboardSyncStatusValue.idle),
);

final dashboardSectionStateProvider =
    Provider.family<DashboardSectionState, DashboardSection>((ref, section) {
      final snapshot = ref.watch(dashboardControllerProvider).valueOrNull;
      return snapshot?.sectionState(section) ??
          DashboardSectionState(section: section);
    });
