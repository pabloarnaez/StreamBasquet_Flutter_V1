import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../dashboard/application/providers/dashboard_providers.dart';
import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import 'dashboard_match_tile.dart';
import 'dashboard_section.dart';

/// Sección "Próximos partidos" (horizonte 7 días, máx. 10, cronológico).
class UpcomingMatchesSection extends ConsumerWidget {
  const UpcomingMatchesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      dashboardSectionStateProvider(DashboardSection.upcomingMatches),
    );
    final matches = ref.watch(upcomingMatchesProvider);
    return DashboardSectionCard(
      state: state,
      title: 'Próximos partidos',
      icon: Icons.event_available,
      emptyText: 'No hay próximos partidos en los próximos 7 días.',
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
