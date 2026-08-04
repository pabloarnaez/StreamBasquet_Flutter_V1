import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/components/buttons/sb_buttons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';

/// Página mostrada cuando la organización activa está archivada.
class OrganizationArchivedPage extends ConsumerWidget {
  const OrganizationArchivedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.archive_outlined,
                    size: 72,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Organización archivada',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Esta organización fue archivada y ya no puede operar. '
                    'Elegí otra organización o contactá al administrador.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SbPrimaryButton(
                    label: 'Elegir organización',
                    onPressed: () => context.go(AppRoutes.organizations),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SbTextButton(
                    label: 'Cerrar sesión',
                    onPressed: () => context.go(AppRoutes.login),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
