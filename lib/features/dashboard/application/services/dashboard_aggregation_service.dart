import '../../../audit/domain/entities/audit_entry.dart';
import '../../../authorization/domain/catalog/permission_catalog.dart';
import '../../../convocations/domain/entities/convocation.dart';
import '../../../convocations/domain/enums/convocation_status.dart';
import '../../../control_table/domain/entities/control_table_models.dart';
import '../../../matches/domain/entities/match.dart';
import '../../../matches/domain/enums/match_status.dart';
import '../../../organizations/domain/enums/organization_module.dart';
import '../../domain/entities/dashboard_activity_item.dart';
import '../../domain/entities/dashboard_alert.dart';
import '../../domain/entities/dashboard_match_summary.dart';
import '../../domain/entities/dashboard_metric.dart';
import '../../domain/entities/dashboard_quick_action.dart';
import '../../domain/entities/dashboard_section_state.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/entities/dashboard_sync_status.dart';
import '../../domain/services/dashboard_quick_action_catalog.dart';

/// Servicio puro de agregación del dashboard institucional.
///
/// No accede a repositorios ni datos: recibe los datos crudos ya resueltos
/// (tenant-aware) y produce el [DashboardSnapshot] con todas sus secciones,
/// alertas, métricas, accesos rápidos y personalización por rol/permiso.
class DashboardAggregationService {
  const DashboardAggregationService();

  static const int upcomingHorizonDays = 7;
  static const int maxUpcomingMatches = 10;
  static const int maxActivityItems = 10;

  DashboardSnapshot build({
    required String tenantId,
    required DateTime nowUtc,
    required Duration tenantOffset,
    required Set<OrganizationModule> enabledModules,
    required Set<String> permissions,
    required Set<String> roleCodes,
    required List<Match> matches,
    required Map<String, String> teamNames,
    required Map<String, ControlTableStatus> controlStatus,
    required List<Convocation> convocations,
    required DashboardSyncStatus syncStatus,
    required List<AuditEntry> auditEntries,
    required int activeTeams,
    required int activePlayers,
    required Map<DashboardSection, String> sectionErrors,
  }) {
    final now = nowUtc.toUtc();

    final matchesEnabled = enabledModules.contains(OrganizationModule.matches);
    final convocationsEnabled = enabledModules.contains(
      OrganizationModule.convocations,
    );
    final controlEnabled = enabledModules.contains(
      OrganizationModule.controlTable,
    );
    final liveEnabled =
        enabledModules.contains(OrganizationModule.liveStreaming) ||
        enabledModules.contains(OrganizationModule.liveFeed);
    final auditEnabled = enabledModules.contains(OrganizationModule.audit);

    final convocationByMatch = <String, List<Convocation>>{};
    for (final c in convocations) {
      convocationByMatch.putIfAbsent(c.matchId, () => []).add(c);
    }

    final summaries = <DashboardMatchSummary>[];
    for (final match in matches) {
      if (match.organizationId != tenantId) continue;
      if (match.status == MatchStatus.cancelled) continue;
      summaries.add(
        _toSummary(
          match,
          teamNames: teamNames,
          controlStatus: controlStatus,
          convocations: convocationByMatch[match.id] ?? const [],
          tenantOffset: tenantOffset,
        ),
      );
    }
    summaries.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    final today =
        summaries
            .where((s) => _sameLocalDay(s.scheduledAt, now, tenantOffset))
            .toList();

    final endHorizon = now.toUtc().add(
      const Duration(days: upcomingHorizonDays),
    );
    final upcoming =
        summaries
            .where(
              (s) =>
                  s.scheduledAt.isAfter(now) &&
                  s.scheduledAt.isBefore(endHorizon) &&
                  !_sameLocalDay(s.scheduledAt, now, tenantOffset),
            )
            .take(maxUpcomingMatches)
            .toList();

    final pendingConv =
        summaries
            .where(
              (s) =>
                  _sameLocalDay(s.scheduledAt, now, tenantOffset) ||
                  (s.scheduledAt.isAfter(now) &&
                      s.scheduledAt.isBefore(endHorizon)),
            )
            .where((s) => s.hasPendingConvocations)
            .take(maxUpcomingMatches)
            .toList();

    final controlSummary = _controlSummary(today);

    final alerts = _buildAlerts(
      today: today,
      upcoming: upcoming,
      syncStatus: syncStatus,
      sectionErrors: sectionErrors,
      matchesEnabled: matchesEnabled,
      convocationsEnabled: convocationsEnabled,
      controlEnabled: controlEnabled,
      liveEnabled: liveEnabled,
    );

    final metrics = _buildMetrics(
      todayCount: today.length,
      upcomingCount: upcoming.length,
      pendingConvCount: pendingConv.length,
      matches: matches,
      now: now,
      syncStatus: syncStatus,
      activeTeams: activeTeams,
      activePlayers: activePlayers,
      enabledModules: enabledModules,
    );

    final quickActions = _buildQuickActions(
      enabledModules: enabledModules,
      permissions: permissions,
      roleCodes: roleCodes,
    );

    final activity = _buildActivity(
      auditEntries: auditEntries,
      permissions: permissions,
      auditEnabled: auditEnabled,
    );

    final sections = <DashboardSection, DashboardSectionState>{
      DashboardSection.todayMatches: _state(
        DashboardSection.todayMatches,
        sectionErrors,
        empty: today.isEmpty,
        disabled: !matchesEnabled,
      ),
      DashboardSection.upcomingMatches: _state(
        DashboardSection.upcomingMatches,
        sectionErrors,
        empty: upcoming.isEmpty,
        disabled: !matchesEnabled,
      ),
      DashboardSection.pendingConvocations: _state(
        DashboardSection.pendingConvocations,
        sectionErrors,
        empty: pendingConv.isEmpty,
        disabled: !convocationsEnabled,
      ),
      DashboardSection.controlTable: _state(
        DashboardSection.controlTable,
        sectionErrors,
        empty: today.isEmpty,
        disabled: !controlEnabled,
      ),
      DashboardSection.syncStatus: _state(
        DashboardSection.syncStatus,
        sectionErrors,
        empty: false,
        disabled: !liveEnabled,
      ),
      DashboardSection.alerts: _state(
        DashboardSection.alerts,
        sectionErrors,
        empty: alerts.isEmpty,
      ),
      DashboardSection.metrics: _state(
        DashboardSection.metrics,
        sectionErrors,
        empty: metrics.isEmpty,
      ),
      DashboardSection.activity: _state(
        DashboardSection.activity,
        sectionErrors,
        empty: activity.isEmpty,
        disabled:
            !(auditEnabled &&
                permissions.contains(PermissionCatalog.auditRead)),
      ),
      DashboardSection.quickActions: _state(
        DashboardSection.quickActions,
        sectionErrors,
        empty: quickActions.isEmpty,
      ),
    };

    final readyAt = now.toUtc();
    return DashboardSnapshot(
      tenantId: tenantId,
      generatedAt: readyAt,
      sections: sections,
      todayMatches: today,
      upcomingMatches: upcoming,
      pendingConvocations: pendingConv,
      controlTable: controlSummary,
      syncStatus: syncStatus,
      alerts: alerts,
      metrics: metrics,
      quickActions: quickActions,
      recentActivity: activity,
    );
  }

  DashboardSectionState _state(
    DashboardSection section,
    Map<DashboardSection, String> errors, {
    bool empty = false,
    bool disabled = false,
  }) {
    final error = errors[section];
    if (error != null) {
      return DashboardSectionState(
        section: section,
        loadState: DashboardSectionLoadState.error,
        errorMessage: error,
      );
    }
    if (disabled) {
      return DashboardSectionState(
        section: section,
        loadState: DashboardSectionLoadState.disabled,
      );
    }
    return DashboardSectionState(
      section: section,
      loadState: DashboardSectionLoadState.ready,
      isEmpty: empty,
      lastUpdatedAt: DateTime.now().toUtc(),
    );
  }

  DashboardMatchSummary _toSummary(
    Match match, {
    required Map<String, String> teamNames,
    required Map<String, ControlTableStatus> controlStatus,
    required List<Convocation> convocations,
    required Duration tenantOffset,
  }) {
    final control = controlStatus[match.id];
    final home = convocations.firstWhere(
      (c) => c.teamId == match.homeTeamId,
      orElse:
          () => _emptyConvocation(
            match.id,
            match.homeTeamId,
            match.organizationId,
          ),
    );
    final away = convocations.firstWhere(
      (c) => c.teamId == match.awayTeamId,
      orElse:
          () => _emptyConvocation(
            match.id,
            match.awayTeamId,
            match.organizationId,
          ),
    );

    return DashboardMatchSummary(
      matchId: match.id,
      homeTeamName:
          teamNames[match.homeTeamId] ??
          (match.homeTeamId.isEmpty ? 'Local' : match.homeTeamId),
      awayTeamName:
          teamNames[match.awayTeamId] ??
          (match.awayTeamId.isEmpty ? 'Visitante' : match.awayTeamId),
      venue: match.venue,
      scheduledAt: _tenantLocal(match.scheduledAt, tenantOffset),
      state: _toMatchState(match.status),
      controlState: _toControlState(control),
      homeConvocation: _toConvocationState(home.status),
      awayConvocation: _toConvocationState(away.status),
      isLive: match.status == MatchStatus.inProgress,
    );
  }

  Convocation _emptyConvocation(
    String matchId,
    String teamId,
    String organizationId,
  ) {
    return Convocation(
      id: '',
      matchId: matchId,
      rosterId: '',
      teamId: teamId,
      organizationId: organizationId,
    );
  }

  DashboardMatchState _toMatchState(MatchStatus status) {
    return switch (status) {
      MatchStatus.draft => DashboardMatchState.scheduled,
      MatchStatus.scheduled => DashboardMatchState.scheduled,
      MatchStatus.postponed => DashboardMatchState.postponed,
      MatchStatus.cancelled => DashboardMatchState.cancelled,
      MatchStatus.inProgress => DashboardMatchState.live,
      MatchStatus.completed => DashboardMatchState.completed,
    };
  }

  DashboardControlState _toControlState(ControlTableStatus? status) {
    return switch (status) {
      null => DashboardControlState.none,
      ControlTableStatus.ready => DashboardControlState.ready,
      ControlTableStatus.running => DashboardControlState.running,
      ControlTableStatus.paused => DashboardControlState.paused,
      ControlTableStatus.periodEnded => DashboardControlState.paused,
      ControlTableStatus.finished => DashboardControlState.finished,
    };
  }

  DashboardConvocationState _toConvocationState(ConvocationStatus status) {
    return switch (status) {
      ConvocationStatus.locked => DashboardConvocationState.locked,
      ConvocationStatus.confirmed => DashboardConvocationState.confirmed,
      ConvocationStatus.draft => DashboardConvocationState.draft,
    };
  }

  DashboardControlSummary _controlSummary(List<DashboardMatchSummary> today) {
    const priority = {
      DashboardControlState.running: 4,
      DashboardControlState.paused: 3,
      DashboardControlState.ready: 2,
      DashboardControlState.finished: 1,
      DashboardControlState.none: 0,
    };
    DashboardControlState best = DashboardControlState.none;
    final affected = <String>[];
    for (final match in today) {
      if (priority[match.controlState]! > priority[best]!) {
        best = match.controlState;
        affected
          ..clear()
          ..add(match.matchId);
      }
    }
    return DashboardControlSummary(value: best, affectedMatchIds: affected);
  }

  List<DashboardAlert> _buildAlerts({
    required List<DashboardMatchSummary> today,
    required List<DashboardMatchSummary> upcoming,
    required DashboardSyncStatus syncStatus,
    required Map<DashboardSection, String> sectionErrors,
    required bool matchesEnabled,
    required bool convocationsEnabled,
    required bool controlEnabled,
    required bool liveEnabled,
  }) {
    final alerts = <DashboardAlert>[];

    if (matchesEnabled && convocationsEnabled) {
      final relevant = [...today, ...upcoming]
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      final missing = relevant.where((s) => s.hasPendingConvocations).toList();
      if (missing.isNotEmpty) {
        alerts.add(
          DashboardAlert(
            type: DashboardAlertType.missingConvocations,
            severity: DashboardAlertSeverity.warning,
            title: 'Convocatorias pendientes',
            message:
                '${missing.length} partido(s) tienen convocatorias incompletas.',
          ),
        );
      }
    }

    if (matchesEnabled && controlEnabled) {
      final notReady =
          today
              .where((s) => s.controlState == DashboardControlState.none)
              .toList();
      if (notReady.isNotEmpty) {
        alerts.add(
          DashboardAlert(
            type: DashboardAlertType.controlTableNotReady,
            severity: DashboardAlertSeverity.warning,
            title: 'Mesa de Control sin preparar',
            message:
                '${notReady.length} partido(s) de hoy no tienen sesión de mesa.',
          ),
        );
      }
    }

    if (liveEnabled && syncStatus.hasPending) {
      alerts.add(
        DashboardAlert(
          type: DashboardAlertType.pendingSync,
          severity: DashboardAlertSeverity.info,
          title: 'Sincronización pendiente',
          message:
              '${syncStatus.pendingCount} operación(es) esperan sincronizar.',
        ),
      );
    }

    if (liveEnabled && syncStatus.hasConflict) {
      alerts.add(
        DashboardAlert(
          type: DashboardAlertType.syncConflict,
          severity: DashboardAlertSeverity.critical,
          title: 'Conflicto de sincronización',
          message:
              '${syncStatus.conflictCount} conflicto(s) requieren resolución.',
        ),
      );
    }

    if (sectionErrors.isNotEmpty) {
      alerts.add(
        DashboardAlert(
          type: DashboardAlertType.incompleteData,
          severity: DashboardAlertSeverity.warning,
          title: 'Datos incompletos',
          message: '${sectionErrors.length} sección(es) no pudieron cargarse.',
        ),
      );
    }

    return alerts;
  }

  List<DashboardMetric> _buildMetrics({
    required int todayCount,
    required int upcomingCount,
    required int pendingConvCount,
    required List<Match> matches,
    required DateTime now,
    required DashboardSyncStatus syncStatus,
    required int activeTeams,
    required int activePlayers,
    required Set<OrganizationModule> enabledModules,
  }) {
    final metrics = <DashboardMetric>[];

    if (enabledModules.contains(OrganizationModule.matches)) {
      metrics.add(
        DashboardMetric(
          kind: DashboardMetricKind.todayMatches,
          label: 'Partidos de hoy',
          value: todayCount,
        ),
      );
      metrics.add(
        DashboardMetric(
          kind: DashboardMetricKind.upcomingMatches,
          label: 'Próximos',
          value: upcomingCount,
        ),
      );
      final weekAgo = now.toUtc().subtract(const Duration(days: 7));
      final finishedThisWeek =
          matches
              .where(
                (m) =>
                    m.status == MatchStatus.completed &&
                    m.scheduledAt.isAfter(weekAgo) &&
                    m.scheduledAt.isBefore(now.toUtc()),
              )
              .length;
      metrics.add(
        DashboardMetric(
          kind: DashboardMetricKind.finishedThisWeek,
          label: 'Finalizados 7 días',
          value: finishedThisWeek,
        ),
      );
    }

    if (enabledModules.contains(OrganizationModule.convocations)) {
      metrics.add(
        DashboardMetric(
          kind: DashboardMetricKind.pendingConvocations,
          label: 'Convocatorias pendientes',
          value: pendingConvCount,
        ),
      );
    }

    if (enabledModules.contains(OrganizationModule.liveStreaming) ||
        enabledModules.contains(OrganizationModule.liveFeed)) {
      metrics.add(
        DashboardMetric(
          kind: DashboardMetricKind.pendingSync,
          label: 'Sync pendiente',
          value: syncStatus.pendingCount,
        ),
      );
    }

    if (enabledModules.contains(OrganizationModule.teams)) {
      metrics.add(
        DashboardMetric(
          kind: DashboardMetricKind.activeTeams,
          label: 'Equipos activos',
          value: activeTeams,
        ),
      );
    }

    if (enabledModules.contains(OrganizationModule.players)) {
      metrics.add(
        DashboardMetric(
          kind: DashboardMetricKind.activePlayers,
          label: 'Jugadores activos',
          value: activePlayers,
        ),
      );
    }

    return metrics;
  }

  List<DashboardQuickAction> _buildQuickActions({
    required Set<OrganizationModule> enabledModules,
    required Set<String> permissions,
    required Set<String> roleCodes,
  }) {
    final roleVisible = DashboardQuickActionCatalog.forRoles(roleCodes);
    final result = <DashboardQuickAction>[];
    for (final action in roleVisible) {
      if (action.requiredPermission != null &&
          !permissions.contains(action.requiredPermission)) {
        continue;
      }
      if (_requiresModule(action.id) &&
          !_moduleForAction(action.id).any(enabledModules.contains)) {
        continue;
      }
      result.add(action);
    }
    return result;
  }

  bool _requiresModule(String actionId) {
    switch (actionId) {
      case 'quick.partidos':
      case 'quick.partidos.hoy':
        return true;
      default:
        return false;
    }
  }

  List<OrganizationModule> _moduleForAction(String actionId) {
    switch (actionId) {
      case 'quick.partidos':
      case 'quick.partidos.hoy':
        return const [OrganizationModule.matches];
      case 'quick.equipos':
        return const [OrganizationModule.teams];
      case 'quick.jugadores':
        return const [OrganizationModule.players];
      case 'quick.en-vivo':
        return const [
          OrganizationModule.liveFeed,
          OrganizationModule.liveStreaming,
        ];
      case 'quick.administracion':
        return const [OrganizationModule.settings];
      case 'quick.auditoria':
        return const [OrganizationModule.audit];
      default:
        return const [];
    }
  }

  List<DashboardActivityItem> _buildActivity({
    required List<AuditEntry> auditEntries,
    required Set<String> permissions,
    required bool auditEnabled,
  }) {
    if (!auditEnabled || !permissions.contains(PermissionCatalog.auditRead)) {
      return const [];
    }
    final sorted = List.of(auditEntries)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(maxActivityItems).map((entry) {
      return DashboardActivityItem(
        id: entry.id,
        action: entry.action,
        resourceType: entry.resourceType,
        resourceId: entry.resourceId,
        userName: entry.userId,
        createdAt: entry.createdAt,
      );
    }).toList();
  }

  bool _sameLocalDay(DateTime a, DateTime b, Duration offset) {
    final la = a.toUtc().add(offset);
    final lb = b.toUtc().add(offset);
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  DateTime _tenantLocal(DateTime utc, Duration offset) =>
      utc.toUtc().add(offset);
}
