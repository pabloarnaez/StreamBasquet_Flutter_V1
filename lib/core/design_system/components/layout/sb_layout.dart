import 'package:flutter/material.dart';

import '../../foundations/sb_breakpoints.dart';
import '../../foundations/sb_spacing.dart';

class SbSectionHeader extends StatelessWidget {
  const SbSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('sb-section-header'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: SbSpacing.xs),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(width: SbSpacing.md), action!],
      ],
    );
  }
}

class SbResponsiveContainer extends StatelessWidget {
  const SbResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = SbBreakpoints.wide,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  EdgeInsetsGeometry _responsivePadding(double width) {
    if (width >= SbBreakpoints.desktop) {
      return const EdgeInsets.all(SbSpacing.xl);
    }
    if (width >= SbBreakpoints.tablet) {
      return const EdgeInsets.all(SbSpacing.lg);
    }
    return const EdgeInsets.all(SbSpacing.md);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: ConstrainedBox(
            key: const ValueKey('sb-responsive-content'),
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: padding ?? _responsivePadding(constraints.maxWidth),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
