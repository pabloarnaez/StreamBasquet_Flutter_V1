import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../dashboard/application/providers/dashboard_providers.dart';
import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import 'dashboard_match_tile.dart';
import 'dashboard_section.dart';

/// Sección "Convocatorias pendientes".
class PendingConvocationsSection extends ConsumerWidget {
  const PendingConvocationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      dashboardSectionStateProvider(DashboardSection.pendingConvocations),
    );
    final matches = ref.watch(pendingConvocationsProvider);
    return DashboardSectionCard(
      state: state,
      title: 'Convocatorias pendientes',
      icon: Icons.fact_check_outlined,
      emptyText: 'No hay convocatorias pendientes.',
      disabledText: 'Módulo de convocatorias deshabilitado.',
      builder:
          (context) => Column(
            children: [
              for (final match in matches) ...[
                DashboardMatchTile(match: match),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
    );
  }
}
