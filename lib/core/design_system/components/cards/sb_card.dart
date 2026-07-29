import 'package:flutter/material.dart';

import '../../foundations/sb_spacing.dart';

class SbCard extends StatelessWidget {
  const SbCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(SbSpacing.md),
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Semantics(
      container: true,
      label: semanticLabel,
      button: onTap != null,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
