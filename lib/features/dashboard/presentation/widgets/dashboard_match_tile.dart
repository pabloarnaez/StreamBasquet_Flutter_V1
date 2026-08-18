import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/cards/sb_card.dart';
import '../../domain/entities/dashboard_match_summary.dart';

/// Fila de un partido (hoy / próximos) en el dashboard.
class DashboardMatchTile extends StatelessWidget {
  const DashboardMatchTile({super.key, required this.match});

  final DashboardMatchSummary match;

  String get _timeLabel {
    final t = match.scheduledAt.toLocal();
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get _statusLabel => switch (match.state) {
    DashboardMatchState.scheduled => 'Programado',
    DashboardMatchState.live => 'En vivo',
    DashboardMatchState.postponed => 'Pospuesto',
    DashboardMatchState.completed => 'Finalizado',
    DashboardMatchState.cancelled => 'Cancelado',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLive = match.isLive;
    return SBCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isLive)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              if (isLive) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '$_timeLabel · $_statusLabel',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isLive ? Colors.red : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${match.homeTeamName} vs ${match.awayTeamName}',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (match.venue != null && match.venue!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              match.venue!,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              _Chip(
                label: 'Mesa: ${_controlLabel(match.controlState)}',
                color: _controlColor(match.controlState),
              ),
              _Chip(
                label:
                    match.hasPendingConvocations
                        ? 'Convocatoria pendiente'
                        : 'Convocatorias listas',
                color:
                    match.hasPendingConvocations ? Colors.orange : Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _controlLabel(DashboardControlState state) {
    return switch (state) {
      DashboardControlState.none => 'sin sesión',
      DashboardControlState.ready => 'lista',
      DashboardControlState.running => 'en juego',
      DashboardControlState.paused => 'pausada',
      DashboardControlState.finished => 'finalizada',
    };
  }

  Color? _controlColor(DashboardControlState state) {
    return switch (state) {
      DashboardControlState.none => null,
      DashboardControlState.ready => Colors.blue,
      DashboardControlState.running => Colors.green,
      DashboardControlState.paused => Colors.orange,
      DashboardControlState.finished => Colors.grey,
    };
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: (color ?? Colors.grey).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: color ?? Colors.grey.shade700),
      ),
    );
  }
}
