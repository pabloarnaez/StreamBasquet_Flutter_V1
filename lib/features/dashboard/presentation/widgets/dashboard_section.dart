import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/dashboard_section_state.dart';
import 'dashboard_partial_error.dart';

/// Sección del dashboard que respeta el estado de carga de su
/// [DashboardSectionState] (loading, disabled, error, empty, ready).
class DashboardSectionCard extends StatelessWidget {
  const DashboardSectionCard({
    super.key,
    required this.state,
    required this.title,
    required this.icon,
    required this.builder,
    this.emptyText = 'Sin datos para mostrar.',
    this.disabledText = 'Módulo deshabilitado para este tenant.',
    this.onRetry,
  });

  final DashboardSectionState state;
  final String title;
  final IconData icon;
  final Widget Function(BuildContext) builder;
  final String emptyText;
  final String disabledText;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _content(context),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    switch (state.loadState) {
      case DashboardSectionLoadState.loading:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          ),
        );
      case DashboardSectionLoadState.disabled:
        return _statusBlock(
          context,
          icon: Icons.block,
          text: disabledText,
          color: Theme.of(context).colorScheme.outline,
        );
      case DashboardSectionLoadState.error:
        return DashboardPartialError(
          message: state.errorMessage ?? 'No se pudo cargar.',
          onRetry: onRetry,
        );
      case DashboardSectionLoadState.ready:
        if (state.isEmpty) {
          return _statusBlock(
            context,
            icon: Icons.inbox_outlined,
            text: emptyText,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          );
        }
        return builder(context);
      case DashboardSectionLoadState.idle:
        return const SizedBox.shrink();
    }
  }

  Widget _statusBlock(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: AppSpacing.xs),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
