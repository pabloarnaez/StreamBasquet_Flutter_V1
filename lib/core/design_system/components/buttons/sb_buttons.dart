import 'package:flutter/material.dart';

import '../../foundations/sb_spacing.dart';

enum SbButtonSize { small, medium, large }

double _buttonHeight(SbButtonSize size) => switch (size) {
  SbButtonSize.small => 40,
  SbButtonSize.medium => 48,
  SbButtonSize.large => 56,
};

class SbPrimaryButton extends StatelessWidget {
  const SbPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.size = SbButtonSize.medium,
    this.semanticLabel,
    this.tooltip,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final SbButtonSize size;
  final String? semanticLabel;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      label: semanticLabel ?? label,
      enabled: onPressed != null && !loading,
      child: SizedBox(
        height: _buttonHeight(size),
        child: FilledButton(
          onPressed: loading ? null : onPressed,
          child:
              loading
                  ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : _ButtonLabel(label: label, icon: icon),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class SbSecondaryButton extends StatelessWidget {
  const SbSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.size = SbButtonSize.medium,
    this.semanticLabel,
    this.tooltip,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final SbButtonSize size;
  final String? semanticLabel;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      label: semanticLabel ?? label,
      enabled: onPressed != null && !loading,
      child: SizedBox(
        height: _buttonHeight(size),
        child: OutlinedButton(
          onPressed: loading ? null : onPressed,
          child:
              loading
                  ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : _ButtonLabel(label: label, icon: icon),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class SbTextButton extends StatelessWidget {
  const SbTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      enabled: onPressed != null,
      child: TextButton(
        onPressed: onPressed,
        child: _ButtonLabel(label: label, icon: icon),
      ),
    );
  }
}

class SbIconButton extends StatelessWidget {
  const SbIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.semanticLabel,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel ?? tooltip,
      enabled: onPressed != null,
      child: IconButton(
        icon: Icon(icon),
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: SbSpacing.sm),
        ],
        Text(label),
      ],
    );
  }
}
