import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../dashboard/application/providers/dashboard_providers.dart';
import '../../../dashboard/domain/entities/dashboard_section_state.dart';
import 'dashboard_match_tile.dart';
import 'dashboard_section.dart';

/// Sección "Partidos de hoy".
class TodayMatchesSection extends ConsumerWidget {
  const TodayMatchesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      dashboardSectionStateProvider(DashboardSection.todayMatches),
    );
    final matches = ref.watch(todayMatchesProvider);
    return DashboardSectionCard(
      state: state,
      title: 'Partidos de hoy',
      icon: Icons.today,
      emptyText: 'No hay partidos programados para hoy.',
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
