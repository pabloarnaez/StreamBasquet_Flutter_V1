import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../dashboard/application/providers/dashboard_providers.dart';
import '../../../dashboard/domain/entities/dashboard_activity_item.dart';
import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import 'dashboard_section.dart';

/// Sección "Actividad reciente" (visible solo con permiso de auditoría).
class RecentActivitySection extends ConsumerWidget {
  const RecentActivitySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      dashboardSectionStateProvider(DashboardSection.activity),
    );
    final items = ref.watch(recentActivityProvider);
    return DashboardSectionCard(
      state: state,
      title: 'Actividad reciente',
      icon: Icons.history,
      emptyText: 'Sin actividad reciente.',
      disabledText: 'No tiene permiso para ver auditoría.',
      builder:
          (context) => Column(
            children: [
              for (final item in items) ...[
                _ActivityRow(item: item),
                const Divider(height: AppSpacing.sm),
              ],
            ],
          ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});

  final DashboardActivityItem item;

  String get _timeLabel {
    final t = item.createdAt.toLocal();
    final dd = t.day.toString().padLeft(2, '0');
    final mm = t.month.toString().padLeft(2, '0');
    final hh = t.hour.toString().padLeft(2, '0');
    final min = t.minute.toString().padLeft(2, '0');
    return '$dd/$mm $hh:$min';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.action,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.userName != null && item.userName!.isNotEmpty)
                  Text(
                    item.userName!,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Text(_timeLabel, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
