import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Skeleton de carga del dashboard (layout completo mientras se resuelve).
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView(
      children: [
        _Block(color: base, height: 72),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: _Block(color: base, height: 96)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _Block(color: base, height: 96)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _Block(color: base, height: 120),
        const SizedBox(height: AppSpacing.sm),
        _Block(color: base, height: 140),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.color, required this.height});

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
