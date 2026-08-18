import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../dashboard/application/providers/dashboard_providers.dart';
import '../../../dashboard/domain/entities/dashboard_quick_action.dart';
import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import 'dashboard_section.dart';

/// Grilla de accesos rápidos filtrados por permiso, módulo y rol.
class QuickActionsGrid extends ConsumerWidget {
  const QuickActionsGrid({super.key, this.columns = 2});

  final int columns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      dashboardSectionStateProvider(DashboardSection.quickActions),
    );
    final actions = ref.watch(dashboardQuickActionsProvider);
    return DashboardSectionCard(
      state: state,
      title: 'Accesos rápidos',
      icon: Icons.flash_on_outlined,
      emptyText: 'Sin accesos disponibles.',
      builder: (context) {
        final tiles =
            actions.map((action) => _QuickActionTile(action: action)).toList();
        return LayoutBuilder(
          builder: (context, constraints) {
            final tileWidth = constraints.maxWidth / columns;
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final tile in tiles)
                  SizedBox(width: tileWidth - AppSpacing.sm, child: tile),
              ],
            );
          },
        );
      },
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final DashboardQuickAction action;

  IconData get _icon => switch (action.iconKey) {
    'match' => Icons.sports_basketball,
    'season' => Icons.event,
    'team' => Icons.groups,
    'player' => Icons.people_alt,
    'live' => Icons.live_tv,
    'settings' => Icons.settings,
    'audit' => Icons.receipt_long,
    _ => Icons.arrow_forward,
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(
        context,
      ).colorScheme.secondaryContainer.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(action.route),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_icon, size: 22),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  action.label,
                  style: Theme.of(context).textTheme.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
