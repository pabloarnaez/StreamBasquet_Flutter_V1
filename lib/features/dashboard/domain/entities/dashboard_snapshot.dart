import 'package:equatable/equatable.dart';

import 'dashboard_activity_item.dart';
import 'dashboard_alert.dart';
import 'dashboard_match_summary.dart';
import 'dashboard_metric.dart';
import 'dashboard_quick_action.dart';
import 'dashboard_section_state.dart';
import 'dashboard_sync_status.dart';

/// Snapshot completo del dashboard institucional para un tenant.
///
/// Es inmutable y transporta su [tenantId] para que los consumidores puedan
/// descartar resultados obsoletos tras un cambio A→B→A.
class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.tenantId,
    required this.generatedAt,
    required this.sections,
    this.todayMatches = const [],
    this.upcomingMatches = const [],
    this.pendingConvocations = const [],
    this.controlTable = const DashboardControlSummary(
      value: DashboardControlState.none,
    ),
    this.syncStatus = const DashboardSyncStatus(
      value: DashboardSyncStatusValue.idle,
    ),
    this.alerts = const [],
    this.metrics = const [],
    this.quickActions = const [],
    this.recentActivity = const [],
  });

  /// Identificador del tenant al que pertenece el snapshot. `null` cuando no
  /// hay organización activa (p. ej. tras logout).
  final String? tenantId;
  final DateTime generatedAt;
  final Map<DashboardSection, DashboardSectionState> sections;

  final List<DashboardMatchSummary> todayMatches;
  final List<DashboardMatchSummary> upcomingMatches;
  final List<DashboardMatchSummary> pendingConvocations;
  final DashboardControlSummary controlTable;
  final DashboardSyncStatus syncStatus;
  final List<DashboardAlert> alerts;
  final List<DashboardMetric> metrics;
  final List<DashboardQuickAction> quickActions;
  final List<DashboardActivityItem> recentActivity;

  bool get hasActiveTenant => tenantId != null && tenantId!.isNotEmpty;

  DashboardSectionState sectionState(DashboardSection section) =>
      sections[section] ??
      DashboardSectionState(
        section: section,
        loadState: DashboardSectionLoadState.idle,
      );

  bool hasSectionError(DashboardSection section) =>
      sectionState(section).hasError;

  /// Cualquier sección con estado de error (datos incompletos).
  bool get hasAnySectionError => sections.values.any((s) => s.hasError);

  DashboardSnapshot copyWith({
    String? tenantId,
    DateTime? generatedAt,
    Map<DashboardSection, DashboardSectionState>? sections,
    List<DashboardMatchSummary>? todayMatches,
    List<DashboardMatchSummary>? upcomingMatches,
    List<DashboardMatchSummary>? pendingConvocations,
    DashboardControlSummary? controlTable,
    DashboardSyncStatus? syncStatus,
    List<DashboardAlert>? alerts,
    List<DashboardMetric>? metrics,
    List<DashboardQuickAction>? quickActions,
    List<DashboardActivityItem>? recentActivity,
  }) {
    return DashboardSnapshot(
      tenantId: tenantId ?? this.tenantId,
      generatedAt: generatedAt ?? this.generatedAt,
      sections: sections ?? this.sections,
      todayMatches: todayMatches ?? this.todayMatches,
      upcomingMatches: upcomingMatches ?? this.upcomingMatches,
      pendingConvocations: pendingConvocations ?? this.pendingConvocations,
      controlTable: controlTable ?? this.controlTable,
      syncStatus: syncStatus ?? this.syncStatus,
      alerts: alerts ?? this.alerts,
      metrics: metrics ?? this.metrics,
      quickActions: quickActions ?? this.quickActions,
      recentActivity: recentActivity ?? this.recentActivity,
    );
  }

  @override
  List<Object?> get props => [
    tenantId,
    generatedAt,
    sections,
    todayMatches,
    upcomingMatches,
    pendingConvocations,
    controlTable,
    syncStatus,
    alerts,
    metrics,
    quickActions,
    recentActivity,
  ];
}
