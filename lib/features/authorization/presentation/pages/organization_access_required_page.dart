import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/components/buttons/sb_buttons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../application/providers/authorization_providers.dart';

/// Página mostrada cuando el usuario autenticado no tiene una organización
/// activa para acceder al contenido.
class OrganizationAccessRequiredPage extends ConsumerWidget {
  const OrganizationAccessRequiredPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgState = ref.watch(activeOrganizationControllerProvider);
    final memberships = orgState.memberships;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.apartment_outlined,
                    size: 72,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Elegí una organización',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Para continuar necesitás seleccionar una organización.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (memberships.isEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'No pertenecés a ninguna organización todavía.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  if (memberships.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    ...memberships.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: SbSecondaryButton(
                          label: 'Organización ${m.organizationId}',
                          icon: Icons.arrow_forward,
                          onPressed: () async {
                            await ref
                                .read(
                                  activeOrganizationControllerProvider.notifier,
                                )
                                .selectOrganization(m.organizationId);
                            if (context.mounted) {
                              context.go(AppRoutes.inicio);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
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
