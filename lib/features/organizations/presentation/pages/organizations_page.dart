import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/components/buttons/sb_buttons.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/empty_state/sb_empty_state.dart';
import '../../../../shared/widgets/loading/sb_loading.dart';
import '../../../authorization/application/controllers/active_organization_state.dart';
import '../../../authorization/application/providers/authorization_providers.dart';
import '../../domain/enums/organization_access_status.dart';

/// Página de selección y gestión de organizaciones (multi-tenant).
class OrganizationsPage extends ConsumerStatefulWidget {
  const OrganizationsPage({super.key});

  @override
  ConsumerState<OrganizationsPage> createState() => _OrganizationsPageState();
}

class _OrganizationsPageState extends ConsumerState<OrganizationsPage> {
  @override
  Widget build(BuildContext context) {
    final orgState = ref.watch(activeOrganizationControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Organizaciones'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () => context.go(AppRoutes.login),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child:
                orgState.isLoading
                    ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: SBLoading(),
                    )
                    : _buildContent(orgState),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ActiveOrganizationState orgState) {
    if (!orgState.isLoading &&
        orgState.organizations.isEmpty &&
        orgState.accessStatus != OrganizationAccessStatus.loading) {
      return SBEmptyState(
        icon: Icons.apartment_outlined,
        message:
            'Todavía no pertenecés a ninguna organización. Creá la primera '
            'para empezar.',
        actionLabel: 'Crear organización',
        onAction: () => context.push(AppRoutes.organizationNew),
      );
    }

    final organizations = orgState.organizations;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          'Elegí una organización',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'El contenido que veas queda aislado por organización.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        if (organizations.isEmpty)
          const SBEmptyState(
            icon: Icons.apartment_outlined,
            message: 'No hay organizaciones disponibles',
          )
        else
          ...organizations.map(
            (org) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _OrganizationTile(
                name: org.name,
                slug: org.slug,
                isActive: org.id == orgState.activeOrganizationId,
                isArchived: org.isArchived,
                onTap: () {
                  ref
                      .read(activeOrganizationControllerProvider.notifier)
                      .selectOrganization(org.id);
                  context.go(AppRoutes.inicio);
                },
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        SbSecondaryButton(
          label: 'Crear nueva organización',
          icon: Icons.add,
          onPressed: () => context.push(AppRoutes.organizationNew),
        ),
        const SizedBox(height: AppSpacing.md),
        SbTextButton(
          label: 'Cerrar sesión',
          onPressed: () => context.go(AppRoutes.login),
        ),
      ],
    );
  }
}

class _OrganizationTile extends StatelessWidget {
  const _OrganizationTile({
    required this.name,
    required this.slug,
    required this.isActive,
    required this.isArchived,
    required this.onTap,
  });

  final String name;
  final String slug;
  final bool isActive;
  final bool isArchived;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: isActive ? scheme.primaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primary,
          child: Icon(
            isArchived ? Icons.archive_outlined : Icons.apartment_outlined,
            color: scheme.onPrimary,
          ),
        ),
        title: Text(name),
        subtitle: Text('@$slug${isArchived ? ' · archivada' : ''}'),
        trailing:
            isActive
                ? Icon(Icons.check_circle, color: scheme.primary)
                : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
