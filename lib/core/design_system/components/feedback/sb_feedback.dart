import 'package:flutter/material.dart';

import '../../foundations/sb_spacing.dart';
import '../buttons/sb_buttons.dart';

class SbEmptyState extends StatelessWidget {
  const SbEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: icon,
      title: title,
      message: message,
      action:
          actionLabel != null && onAction != null
              ? SbPrimaryButton(label: actionLabel!, onPressed: onAction)
              : null,
    );
  }
}

class SbErrorState extends StatelessWidget {
  const SbErrorState({
    super.key,
    required this.title,
    this.message,
    this.retryLabel = 'Reintentar',
    this.onRetry,
  });

  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: Icons.error_outline,
      iconColor: Theme.of(context).colorScheme.error,
      title: title,
      message: message,
      action:
          onRetry == null
              ? null
              : SbPrimaryButton(label: retryLabel, onPressed: onRetry),
    );
  }
}

class SbLoadingIndicator extends StatelessWidget {
  const SbLoadingIndicator({
    super.key,
    this.label = 'Cargando',
    this.compact = false,
  });

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      liveRegion: true,
      child:
          compact
              ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
              : Center(
                child: Padding(
                  padding: const EdgeInsets.all(SbSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: SbSpacing.md),
                      Text(label),
                    ],
                  ),
                ),
              ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.title,
    this.iconColor,
    this.message,
    this.action,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(SbSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 56,
                color:
                    iconColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: SbSpacing.md),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: SbSpacing.sm),
                Text(
                  message!,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: SbSpacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
