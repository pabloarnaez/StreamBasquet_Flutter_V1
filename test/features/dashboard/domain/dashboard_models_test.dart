import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_activity_item.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_alert.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_match_summary.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_metric.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_section_state.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_snapshot.dart';

void main() {
  final now = DateTime.utc(2026, 8, 8);

  group('Dashboard domain models (SB-024)', () {
    test('DashboardSnapshot transporta el tenant y es inmutable', () {
      final snapshot = DashboardSnapshot(
        tenantId: 'org-a',
        generatedAt: now,
        sections: const {},
      );
      expect(snapshot.hasActiveTenant, isTrue);
      expect(snapshot.copyWith(tenantId: 'org-b').tenantId, 'org-b');
      expect(snapshot.tenantId, 'org-a');
    });

    test('sectionState devuelve idle por defecto', () {
      final snapshot = DashboardSnapshot(
        tenantId: 'org-a',
        generatedAt: now,
        sections: const {},
      );
      final state = snapshot.sectionState(DashboardSection.metrics);
      expect(state.loadState, DashboardSectionLoadState.idle);
    });

    test('DashboardMatchSummary expone convocatorias pendientes', () {
      final locked = DashboardMatchSummary(
        matchId: 'm',
        homeTeamName: 'A',
        awayTeamName: 'B',
        scheduledAt: now,
        state: DashboardMatchState.scheduled,
        homeConvocation: DashboardConvocationState.locked,
        awayConvocation: DashboardConvocationState.locked,
      );
      expect(locked.hasPendingConvocations, isFalse);
      final draft = DashboardMatchSummary(
        matchId: 'm2',
        homeTeamName: 'A',
        awayTeamName: 'B',
        scheduledAt: now,
        state: DashboardMatchState.scheduled,
        homeConvocation: DashboardConvocationState.draft,
        awayConvocation: DashboardConvocationState.locked,
      );
      expect(draft.hasPendingConvocations, isTrue);
    });

    test('DashboardAlert conserva tipo y severidad', () {
      const alert = DashboardAlert(
        type: DashboardAlertType.syncConflict,
        severity: DashboardAlertSeverity.critical,
        title: 'Conflicto',
      );
      expect(alert.severity, DashboardAlertSeverity.critical);
      expect(alert.type, DashboardAlertType.syncConflict);
    });

    test('DashboardMetric y DashboardActivityItem conservan valor', () {
      const metric = DashboardMetric(
        kind: DashboardMetricKind.todayMatches,
        label: 'Hoy',
        value: 4,
      );
      expect(metric.value, 4);
      final activity = DashboardActivityItem(
        id: 'a',
        action: 'x',
        resourceType: 'match',
        createdAt: now,
      );
      expect(activity.createdAt.year, 2026);
    });
  });
}
