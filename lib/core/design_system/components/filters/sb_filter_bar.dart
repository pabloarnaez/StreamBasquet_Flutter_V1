import 'package:flutter/material.dart';

import '../../foundations/sb_spacing.dart';

class SbFilterBar extends StatelessWidget {
  const SbFilterBar({
    super.key,
    required this.children,
    this.clearLabel = 'Limpiar filtros',
    this.onClear,
  });

  final List<Widget> children;
  final String clearLabel;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Filtros',
      child: Wrap(
        spacing: SbSpacing.sm,
        runSpacing: SbSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...children,
          if (onClear != null)
            TextButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.filter_alt_off),
              label: Text(clearLabel),
            ),
        ],
      ),
    );
  }
}
