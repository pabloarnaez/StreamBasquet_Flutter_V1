import '../../../authorization/domain/entities/organization_membership.dart';
import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_context.dart';
import '../../domain/entities/organization_settings.dart';
import '../../domain/enums/organization_access_status.dart';
import '../../domain/repositories/organization_repository.dart';
import '../../domain/repositories/organization_settings_repository.dart';
import '../../domain/services/cross_tenant_rules.dart';

/// Resultado de resolver el contexto multi-tenant de un usuario.
class TenantContextResolution {
  const TenantContextResolution({
    required this.context,
    this.organizations = const [],
    this.selectedOrganizationId,
    this.error,
  });

  final OrganizationContext context;
  final List<Organization> organizations;
  final String? selectedOrganizationId;
  final String? error;
}

/// Servicio que resuelve el contexto multi-tenant de un usuario.
///
/// Combina membresías de autorización con organizaciones y settings para
/// producir un [OrganizationContext] con el estado de acceso correspondiente.
/// Es la única puerta de entrada al contexto de tenant para la UI y los
/// guards.
class TenantContextService {
  TenantContextService({
    required this.organizationRepository,
    required this.settingsRepository,
    required this.crossTenantRules,
  });

  final OrganizationRepository organizationRepository;
  final OrganizationSettingsRepository settingsRepository;
  final CrossTenantRules crossTenantRules;

  /// Resuelve el contexto para [userId] dado el conjunto de membresías.
  ///
  /// Si [preferredOrganizationId] se indica y el usuario pertenece a esa
  /// organización, se selecciona; de lo contrario se usa la primera membresía
  /// activa.
  Future<TenantContextResolution> resolveForUser({
    required String userId,
    required List<OrganizationMembership> memberships,
    String? preferredOrganizationId,
  }) async {
    if (memberships.isEmpty) {
      return TenantContextResolution(
        context: const OrganizationContext(
          accessStatus: OrganizationAccessStatus.noOrganizations,
        ),
      );
    }

    final userMemberships =
        memberships.where((membership) => membership.userId == userId).toList();
    if (userMemberships.isEmpty) {
      return TenantContextResolution(
        context: const OrganizationContext(
          accessStatus: OrganizationAccessStatus.accessDenied,
          error: 'Las membresías no pertenecen al usuario autenticado.',
        ),
      );
    }

    final activeMemberships =
        userMemberships.where((membership) => membership.isActive).toList();
    if (activeMemberships.isEmpty) {
      return TenantContextResolution(
        context: const OrganizationContext(
          accessStatus: OrganizationAccessStatus.selectionRequired,
        ),
      );
    }

    final orgIds = activeMemberships.map((m) => m.organizationId).toSet();

    final organizations = <Organization>[];
    for (final orgId in orgIds) {
      final org = await organizationRepository.getById(orgId);
      if (org != null) organizations.add(org);
    }

    if (preferredOrganizationId != null &&
        !activeMemberships.any(
          (membership) => membership.organizationId == preferredOrganizationId,
        )) {
      return TenantContextResolution(
        context: const OrganizationContext(
          accessStatus: OrganizationAccessStatus.accessDenied,
          error: 'La membresía no habilita la organización solicitada.',
        ),
        organizations: organizations,
      );
    }

    final selectedId = preferredOrganizationId;
    final selected = organizations.where((o) => o.id == selectedId).firstOrNull;
    final activeMembership = activeMemberships.firstWhere(
      (m) => m.organizationId == selected?.id,
      orElse: () => activeMemberships.first,
    );
    final activeOrg =
        organizations
            .where((o) => o.id == activeMembership.organizationId)
            .firstOrNull;

    if (activeOrg == null) {
      return TenantContextResolution(
        context: const OrganizationContext(
          accessStatus: OrganizationAccessStatus.selectionRequired,
        ),
        selectedOrganizationId: null,
        organizations: organizations,
      );
    }

    final settings = await settingsRepository.getByOrganization(activeOrg.id);
    final decision = crossTenantRules.evaluateAccess(
      organizationId: activeOrg.id,
      organization: activeOrg,
      isMember: true,
    );

    return TenantContextResolution(
      context: OrganizationContext(
        accessStatus: decision.accessStatus,
        organization: activeOrg,
        settings: settings,
        error: decision.reason,
      ),
      selectedOrganizationId: activeOrg.id,
      organizations: organizations,
    );
  }

  Future<bool> canAccessOrganization({
    required String organizationId,
    required List<OrganizationMembership> memberships,
  }) async {
    final membership =
        memberships
            .where(
              (item) => item.organizationId == organizationId && item.isActive,
            )
            .firstOrNull;
    final organization = await organizationRepository.getById(organizationId);
    return membership != null && organization?.isActive == true;
  }

  Future<Organization> requireOrganization(String organizationId) async {
    final organization = await organizationRepository.getById(organizationId);
    if (organization == null) {
      throw StateError('La organización solicitada no existe.');
    }
    if (!organization.isActive) {
      throw StateError('La organización solicitada no está activa.');
    }
    return organization;
  }

  void validateResourceTenant({
    required String resourceOrganizationId,
    required String? activeOrganizationId,
    String resourceLabel = 'El recurso',
  }) {
    crossTenantRules.ensureOwnedByActiveTenant(
      entityOrganizationId: resourceOrganizationId,
      activeOrganizationId: activeOrganizationId,
      entityLabel: resourceLabel,
    );
  }

  /// Crea una organización nueva y la marca como contexto activo del creador.
  Future<OrganizationContext> createOrganization({
    required Organization organization,
    required OrganizationSettings settings,
  }) async {
    await organizationRepository.create(organization);
    await settingsRepository.save(organization.id, settings);
    return OrganizationContext(
      accessStatus: OrganizationAccessStatus.active,
      organization: organization,
      settings: settings,
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
