import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/role.dart';
import '../../domain/repositories/membership_repository.dart';
import '../../domain/repositories/role_repository.dart';
import '../providers/authorization_providers.dart';
import 'active_organization_state.dart';

/// Controlador del contexto de organización activa.
///
/// Carga las membresías del usuario autenticado, permite seleccionar una
/// organización activa y expone los roles vigentes en ella. Los guards del
/// router y la UI consumen este estado para decidir acceso.
class ActiveOrganizationController extends Notifier<ActiveOrganizationState> {
  @override
  ActiveOrganizationState build() {
    return const ActiveOrganizationState();
  }

  MembershipRepository get _membershipRepository =>
      ref.read(membershipRepositoryProvider);
  RoleRepository get _roleRepository => ref.read(roleRepositoryProvider);

  /// Carga las membresías de [userId] y selecciona la primera activa.
  Future<void> loadMemberships(String userId) async {
    state = state.copyWith(isLoading: true);
    final memberships = await _membershipRepository.getByUser(userId);
    final active =
        memberships
            .where((m) => m.isActive)
            .map((m) => m.organizationId)
            .firstOrNull;
    state = ActiveOrganizationState(
      memberships: memberships,
      activeOrganizationId: active,
      isLoading: false,
    );
    await _reloadRoles();
  }

  /// Selecciona una organización activa por [organizationId].
  Future<void> selectOrganization(String organizationId) async {
    state = state.copyWith(activeOrganizationId: organizationId);
    await _reloadRoles();
  }

  Future<void> refreshMemberships(String userId) async {
    await loadMemberships(userId);
  }

  Future<void> _reloadRoles() async {
    final activeMembership = state.activeMembership;
    if (activeMembership == null) {
      state = state.copyWith(roles: const []);
      return;
    }
    final roles = <Role>[];
    for (final roleId in activeMembership.roleIds) {
      final role = await _roleRepository.getByCode(roleId);
      if (role != null) roles.add(role);
    }
    state = state.copyWith(roles: roles);
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
