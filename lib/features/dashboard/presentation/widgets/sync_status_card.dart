import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../dashboard/application/providers/dashboard_providers.dart';
import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import '../../../dashboard/domain/entities/dashboard_sync_status.dart';
import 'dashboard_section.dart';

/// Tarjeta de estado de sync/live del dashboard.
class SyncStatusCard extends ConsumerWidget {
  const SyncStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      dashboardSectionStateProvider(DashboardSection.syncStatus),
    );
    final status = ref.watch(dashboardSyncStatusProvider);
    return DashboardSectionCard(
      state: state,
      title: 'Sincronización',
      icon: Icons.sync,
      emptyText: 'Sin actividad de sincronización.',
      disabledText: 'Módulo en vivo deshabilitado.',
      builder: (context) => _StatusBody(status: status),
    );
  }
}

class _StatusBody extends StatelessWidget {
  const _StatusBody({required this.status});

  final DashboardSyncStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = _presentation(status);
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (status.hasPending)
                Text(
                  '${status.pendingCount} operación(es) pendiente(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (status.hasConflict)
                Text(
                  '${status.conflictCount} conflicto(s)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              if (status.sequenceGap)
                Text(
                  'Secuencia incompleta',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ],
    );
  }

  (String, Color, IconData) _presentation(DashboardSyncStatus s) {
    switch (s.value) {
      case DashboardSyncStatusValue.live:
        return ('En vivo', Colors.green, Icons.live_tv);
      case DashboardSyncStatusValue.offline:
        return ('Sin conexión', Colors.orange, Icons.cloud_off);
      case DashboardSyncStatusValue.reconnecting:
        return ('Reconectando', Colors.orange, Icons.sync);
      case DashboardSyncStatusValue.pending:
        return ('Sync pendiente', Colors.orange, Icons.sync_problem);
      case DashboardSyncStatusValue.conflict:
        return ('Conflicto', Colors.red, Icons.sync);
      case DashboardSyncStatusValue.sequenceGap:
        return ('Secuencia incompleta', Colors.red, Icons.warning);
      case DashboardSyncStatusValue.idle:
        return ('Sincronizado', Colors.green, Icons.cloud_done);
    }
  }
}
