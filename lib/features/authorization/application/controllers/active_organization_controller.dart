import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../organizations/application/providers/organization_providers.dart';
import '../../../organizations/application/services/tenant_context_service.dart';
import '../../../organizations/application/services/organization_provisioning_service.dart';
import '../../../organizations/application/services/organization_audit_service.dart';
import '../../../organizations/domain/entities/organization.dart';
import '../../../organizations/domain/entities/organization_settings.dart';
import '../../../organizations/domain/enums/organization_access_status.dart';
import '../../domain/entities/role.dart';
import '../../domain/repositories/membership_repository.dart';
import '../../domain/repositories/role_repository.dart';
import '../providers/authorization_providers.dart';
import 'active_organization_state.dart';

/// Controlador del contexto de organización activa.
///
/// Carga las membresías del usuario autenticado, resuelve el contexto
/// multi-tenant (organización activa, settings y estado de acceso) y expone
/// los roles vigentes en ella. Los guards del router y la UI consumen este
/// estado para decidir acceso.
class ActiveOrganizationController extends Notifier<ActiveOrganizationState> {
  int _operationVersion = 0;

  @override
  ActiveOrganizationState build() {
    return const ActiveOrganizationState();
  }

  MembershipRepository get _membershipRepository =>
      ref.read(membershipRepositoryProvider);
  RoleRepository get _roleRepository => ref.read(roleRepositoryProvider);
  TenantContextService get _tenantContextService =>
      ref.read(tenantContextServiceProvider);
  OrganizationProvisioningService get _provisioningService =>
      ref.read(organizationProvisioningServiceProvider);
  OrganizationAuditService get _auditService =>
      ref.read(organizationAuditServiceProvider);

  /// Carga las membresías de [userId] y resuelve el contexto multi-tenant.
  Future<void> loadMemberships(String userId) async {
    final operationVersion = ++_operationVersion;
    state = state.copyWith(isLoading: true, clearError: true);
    final memberships = await _membershipRepository.getByUser(userId);
    if (operationVersion != _operationVersion) return;
    final resolution = await _tenantContextService.resolveForUser(
      userId: userId,
      memberships: memberships,
    );
    if (operationVersion != _operationVersion) return;
    state = ActiveOrganizationState(
      memberships: memberships,
      activeOrganizationId: resolution.selectedOrganizationId,
      organizations: resolution.organizations,
      activeOrganization: resolution.context.organization,
      activeOrganizationSettings: resolution.context.settings,
      accessStatus: resolution.context.accessStatus,
      error: resolution.context.error,
      isLoading: false,
    );
    await _reloadRoles(operationVersion);
  }

  /// Selecciona una organización activa por [organizationId].
  Future<void> selectOrganization(String organizationId) async {
    final operationVersion = ++_operationVersion;
    final memberships = state.memberships;
    final organizations = state.organizations;
    final userId = state.activeMembership?.userId;
    state = ActiveOrganizationState(
      memberships: memberships,
      organizations: organizations,
      isLoading: true,
      accessStatus: OrganizationAccessStatus.loading,
    );
    late final TenantContextResolution resolution;
    try {
      resolution = await _tenantContextService.resolveForUser(
        userId: userId ?? '',
        memberships: memberships,
        preferredOrganizationId: organizationId,
      );
    } catch (error) {
      if (userId != null && userId.isNotEmpty) {
        _auditService.record(
          event: OrganizationAuditEvent.organizationSwitchFailed,
          actorId: userId,
          organizationId: organizationId,
          resourceType: 'organization',
          resourceId: organizationId,
          metadata: {'errorType': error.runtimeType.toString()},
        );
      }
      rethrow;
    }
    if (operationVersion != _operationVersion) return;
    state = ActiveOrganizationState(
      memberships: memberships,
      activeOrganizationId: resolution.selectedOrganizationId,
      organizations: resolution.organizations,
      activeOrganization: resolution.context.organization,
      activeOrganizationSettings: resolution.context.settings,
      accessStatus: resolution.context.accessStatus,
      error: resolution.context.error,
      isLoading: false,
    );
    await _reloadRoles(operationVersion);
    if (userId != null && resolution.selectedOrganizationId != null) {
      _auditService.record(
        event: OrganizationAuditEvent.organizationSelected,
        actorId: userId,
        organizationId: resolution.selectedOrganizationId!,
        resourceType: 'organization',
        resourceId: resolution.selectedOrganizationId,
      );
    }
  }

  /// Cambia la organización activa (alias de [selectOrganization]).
  Future<void> switchOrganization(String organizationId) {
    return selectOrganization(organizationId);
  }

  /// Refresca el contexto desde cero.
  Future<void> refresh(String userId) => loadMemberships(userId);

  /// Limpia el contexto (p. ej. al cerrar sesión).
  void clear() {
    final membership = state.activeMembership;
    if (membership != null) {
      _auditService.record(
        event: OrganizationAuditEvent.tenantContextCleared,
        actorId: membership.userId,
        organizationId: membership.organizationId,
        resourceType: 'tenantContext',
      );
    }
    _operationVersion++;
    state = const ActiveOrganizationState();
  }

  /// Crea una organización nueva y la activa como contexto.
  Future<void> createOrganization({
    required Organization organization,
    required OrganizationSettings settings,
    required String actorId,
    required String idempotencyKey,
  }) async {
    final operationVersion = ++_operationVersion;
    final previous = state;
    state = ActiveOrganizationState(
      memberships: state.memberships,
      organizations: state.organizations,
      isLoading: true,
      accessStatus: OrganizationAccessStatus.loading,
    );
    try {
      await _provisioningService.provision(
        organization: organization,
        organizationSettings: settings,
        actorId: actorId,
        idempotencyKey: idempotencyKey,
        onSelectActive: (result) async {
          if (operationVersion != _operationVersion) {
            // Selección obsoleta: el servicio revierte todo el provisioning
            // para no dejar datos huérfanos sin contexto activo.
            throw StateError(
              'Provisioning superado por una operación más reciente.',
            );
          }
          final memberships = [...state.memberships, result.membership];
          state = ActiveOrganizationState(
            memberships: memberships,
            activeOrganizationId: organization.id,
            organizations: [...state.organizations, organization],
            activeOrganization: organization,
            activeOrganizationSettings: settings,
            accessStatus: OrganizationAccessStatus.active,
            isLoading: false,
          );
          await _reloadRoles(operationVersion);
        },
      );
    } catch (_) {
      if (operationVersion == _operationVersion) {
        state = previous.copyWith(isLoading: false);
      }
      rethrow;
    }
    if (operationVersion != _operationVersion) return;
  }

  Future<void> _reloadRoles(int operationVersion) async {
    final activeMembership = state.activeMembership;
    if (activeMembership == null) {
      state = state.copyWith(roles: const []);
      return;
    }
    final roles = <Role>[];
    for (final roleId in activeMembership.roleIds) {
      final role = await _roleRepository.getByCode(roleId);
      if (operationVersion != _operationVersion) return;
      if (role != null) roles.add(role);
    }
    state = state.copyWith(roles: roles);
  }
}
