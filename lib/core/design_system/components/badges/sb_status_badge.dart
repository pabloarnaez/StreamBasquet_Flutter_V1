import 'package:flutter/material.dart';

import '../../foundations/sb_colors.dart';
import '../../foundations/sb_radius.dart';
import '../../foundations/sb_spacing.dart';

enum SbStatusTone { neutral, info, success, warning, error }

class SbStatusBadge extends StatelessWidget {
  const SbStatusBadge({
    super.key,
    required this.label,
    this.tone = SbStatusTone.neutral,
    this.icon,
  });

  final String label;
  final SbStatusTone tone;
  final IconData? icon;

  Color _toneColor(ColorScheme colors) => switch (tone) {
    SbStatusTone.neutral => colors.onSurfaceVariant,
    SbStatusTone.info => SbColors.info,
    SbStatusTone.success => SbColors.success,
    SbStatusTone.warning => SbColors.warning,
    SbStatusTone.error => colors.error,
  };

  @override
  Widget build(BuildContext context) {
    final color = _toneColor(Theme.of(context).colorScheme);
    return Semantics(
      label: 'Estado: $label',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: SbRadius.fullBorder,
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SbSpacing.sm,
            vertical: SbSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: color),
                const SizedBox(width: SbSpacing.xs),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
