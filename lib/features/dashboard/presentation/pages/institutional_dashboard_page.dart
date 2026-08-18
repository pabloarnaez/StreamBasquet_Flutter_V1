import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/appbar/sb_app_bar.dart';
import '../../../../shared/widgets/scaffold/sb_scaffold.dart';
import '../../application/providers/dashboard_providers.dart';
import '../../domain/entities/dashboard_match_summary.dart';
import '../../domain/entities/dashboard_section_state.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../widgets/dashboard_alerts_section.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_metric_card.dart';
import '../widgets/dashboard_section.dart';
import '../widgets/dashboard_skeleton.dart';
import '../widgets/pending_convocations_section.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/recent_activity_section.dart';
import '../widgets/sync_status_card.dart';
import '../widgets/today_matches_section.dart';
import '../widgets/upcoming_matches_section.dart';

/// Página del dashboard institucional (desktop/tablet/mobile).
class InstitutionalDashboardPage extends ConsumerWidget {
  const InstitutionalDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dashboardSnapshotProvider);

    return SBScaffold(
      appBar: const SBAppBar(title: Text('Panel institucional')),
      body: snapshotAsync.when(
        loading: () => const DashboardSkeleton(),
        error: (error, _) => _DashboardLoadError(error: error),
        data:
            (snapshot) =>
                snapshot.hasActiveTenant
                    ? _DashboardBody(snapshot: snapshot)
                    : const _NoTenant(),
      ),
    );
  }
}

class _NoTenant extends StatelessWidget {
  const _NoTenant();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_balance,
              size: 48,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No hay una organización activa.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Seleccioná una organización para ver el panel.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardLoadError extends ConsumerWidget {
  const _DashboardLoadError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text('No se pudo cargar el panel.', textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.tonalIcon(
              onPressed:
                  () =>
                      ref.read(dashboardControllerProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(dashboardControllerProvider.notifier);
    final onRetry = () => notifier.refresh();

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= 1100) {
          return _desktopLayout(context, onRetry);
        } else if (width >= 700) {
          return _tabletLayout(context, onRetry);
        }
        return _mobileLayout(context, onRetry);
      },
    );

    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardControllerProvider.notifier).refresh(),
      child: Scrollbar(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: content,
        ),
      ),
    );
  }

  Widget _mobileLayout(BuildContext context, VoidCallback onRetry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashboardHeader(),
        const SizedBox(height: AppSpacing.md),
        _metrics(context, onRetry),
        const SizedBox(height: AppSpacing.sm),
        const SyncStatusCard(),
        const SizedBox(height: AppSpacing.sm),
        DashboardSectionCard(
          state: snapshot.sectionState(DashboardSection.controlTable),
          title: 'Mesa de Control',
          icon: Icons.table_chart_outlined,
          disabledText: 'Módulo de mesa deshabilitado.',
          onRetry: onRetry,
          builder:
              (context) => Text(
                _controlText(context),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const DashboardAlertsSection(),
        const SizedBox(height: AppSpacing.sm),
        const TodayMatchesSection(),
        const SizedBox(height: AppSpacing.sm),
        const UpcomingMatchesSection(),
        const SizedBox(height: AppSpacing.sm),
        const PendingConvocationsSection(),
        const SizedBox(height: AppSpacing.sm),
        const QuickActionsGrid(columns: 2),
        const SizedBox(height: AppSpacing.sm),
        const RecentActivitySection(),
      ],
    );
  }

  Widget _tabletLayout(BuildContext context, VoidCallback onRetry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashboardHeader(),
        const SizedBox(height: AppSpacing.md),
        _metrics(context, onRetry, crossAxisCount: 3),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: const [
                  SyncStatusCard(),
                  SizedBox(height: AppSpacing.sm),
                  DashboardAlertsSection(),
                  SizedBox(height: AppSpacing.sm),
                  TodayMatchesSection(),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                children: const [
                  UpcomingMatchesSection(),
                  SizedBox(height: AppSpacing.sm),
                  PendingConvocationsSection(),
                  SizedBox(height: AppSpacing.sm),
                  QuickActionsGrid(columns: 2),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        const RecentActivitySection(),
      ],
    );
  }

  Widget _desktopLayout(BuildContext context, VoidCallback onRetry) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashboardHeader(),
        const SizedBox(height: AppSpacing.md),
        _metrics(context, onRetry, crossAxisCount: 6),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                children: const [
                  TodayMatchesSection(),
                  SizedBox(height: AppSpacing.sm),
                  UpcomingMatchesSection(),
                  SizedBox(height: AppSpacing.sm),
                  PendingConvocationsSection(),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: Column(
                children: const [
                  SyncStatusCard(),
                  SizedBox(height: AppSpacing.sm),
                  DashboardAlertsSection(),
                  SizedBox(height: AppSpacing.sm),
                  QuickActionsGrid(columns: 2),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 2,
              child: Column(children: const [RecentActivitySection()]),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metrics(
    BuildContext context,
    VoidCallback onRetry, {
    int crossAxisCount = 2,
  }) {
    final metrics = snapshot.metrics;
    if (metrics.isEmpty) {
      return DashboardSectionCard(
        state: snapshot.sectionState(DashboardSection.metrics),
        title: 'Métricas',
        icon: Icons.bar_chart,
        onRetry: onRetry,
        builder: (_) => const Text('Sin métricas disponibles.'),
      );
    }
    final tiles = metrics.map((m) => DashboardMetricCard(metric: m)).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = constraints.maxWidth / crossAxisCount;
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
  }

  String _controlText(BuildContext context) {
    return switch (snapshot.controlTable.value) {
      DashboardControlState.none => 'No hay sesión de Mesa activa hoy.',
      DashboardControlState.ready => 'Mesa de Control lista para operar.',
      DashboardControlState.running => 'Hay un partido operándose en Mesa.',
      DashboardControlState.paused => 'Mesa en pausa.',
      DashboardControlState.finished =>
        'Mesa finalizada para los partidos de hoy.',
    };
  }
}
