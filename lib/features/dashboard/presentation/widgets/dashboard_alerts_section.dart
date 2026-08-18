import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../dashboard/application/providers/dashboard_providers.dart';
import '../../../dashboard/domain/entities/dashboard_alert.dart';
import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import 'dashboard_section.dart';

/// Sección de alertas derivadas del estado del tenant.
class DashboardAlertsSection extends ConsumerWidget {
  const DashboardAlertsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      dashboardSectionStateProvider(DashboardSection.alerts),
    );
    final alerts = ref.watch(dashboardAlertsProvider);
    return DashboardSectionCard(
      state: state,
      title: 'Alertas',
      icon: Icons.notifications_outlined,
      emptyText: 'No hay alertas.',
      builder:
          (context) => Column(
            children: [
              for (final alert in alerts) ...[
                _AlertTile(alert: alert),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert});

  final DashboardAlert alert;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (alert.severity) {
      DashboardAlertSeverity.info => scheme.primary,
      DashboardAlertSeverity.warning => Colors.orange,
      DashboardAlertSeverity.critical => scheme.error,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            alert.severity == DashboardAlertSeverity.critical
                ? Icons.warning_amber_rounded
                : Icons.info_outline,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: color),
                ),
                if (alert.message != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    alert.message!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
