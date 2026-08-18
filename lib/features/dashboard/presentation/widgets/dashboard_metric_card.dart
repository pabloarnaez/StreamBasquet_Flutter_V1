import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../domain/entities/dashboard_metric.dart';

/// Tarjeta de métrica básica del dashboard.
class DashboardMetricCard extends StatelessWidget {
  const DashboardMetricCard({super.key, required this.metric});

  final DashboardMetric metric;

  static IconData iconFor(DashboardMetricKind kind) {
    return switch (kind) {
      DashboardMetricKind.todayMatches => Icons.today,
      DashboardMetricKind.upcomingMatches => Icons.event_available,
      DashboardMetricKind.pendingConvocations => Icons.fact_check_outlined,
      DashboardMetricKind.finishedThisWeek => Icons.fact_check,
      DashboardMetricKind.pendingSync => Icons.sync_problem,
      DashboardMetricKind.activeTeams => Icons.groups,
      DashboardMetricKind.activePlayers => Icons.people_alt,
    };
  }

  static Color colorFor(BuildContext context, DashboardMetricKind kind) {
    return switch (kind) {
      DashboardMetricKind.todayMatches => Theme.of(context).colorScheme.primary,
      DashboardMetricKind.upcomingMatches => Colors.blue,
      DashboardMetricKind.pendingConvocations => Colors.orange,
      DashboardMetricKind.finishedThisWeek => Colors.green,
      DashboardMetricKind.pendingSync => Colors.red,
      DashboardMetricKind.activeTeams => Colors.teal,
      DashboardMetricKind.activePlayers => Colors.indigo,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(context, metric.kind);
    return SBCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(metric.kind), size: 28, color: color),
          const SizedBox(height: AppSpacing.xs),
          Text(
            metric.value.toString(),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            metric.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
