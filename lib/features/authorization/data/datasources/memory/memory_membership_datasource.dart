import 'dart:collection';

import '../../../domain/entities/organization_membership.dart';
import '../../../domain/enums/membership_status.dart';

/// Datasource en memoria de membresías (testable, con copias defensivas).
class MemoryMembershipDatasource {
  final List<OrganizationMembership> _memberships = [];

  UnmodifiableListView<OrganizationMembership> getByUser(String userId) {
    return UnmodifiableListView(
      _memberships.where((m) => m.userId == userId).toList(),
    );
  }

  OrganizationMembership? getByUserAndOrganization({
    required String userId,
    required String organizationId,
  }) {
    for (final membership in _memberships) {
      if (membership.userId == userId &&
          membership.organizationId == organizationId) {
        return membership;
      }
    }
    return null;
  }

  OrganizationMembership? getById(String membershipId) {
    for (final membership in _memberships) {
      if (membership.id == membershipId) return membership;
    }
    return null;
  }

  void save(OrganizationMembership membership) {
    final index = _memberships.indexWhere((m) => m.id == membership.id);
    if (index >= 0) {
      _memberships[index] = membership;
    } else {
      _memberships.add(membership);
    }
  }

  void seed(List<OrganizationMembership> memberships) {
    for (final membership in memberships) {
      if (getById(membership.id) == null) {
        _memberships.add(membership);
      }
    }
  }

  void clear() => _memberships.clear();

  List<OrganizationMembership> snapshot() => List.of(_memberships);

  void restore(List<OrganizationMembership> snapshot) {
    _memberships
      ..clear()
      ..addAll(snapshot);
  }

  OrganizationMembership updateStatus({
    required String membershipId,
    required MembershipStatus status,
  }) {
    final index = _memberships.indexWhere((m) => m.id == membershipId);
    if (index < 0) {
      throw StateError('Membership no encontrada: $membershipId');
    }
    final updated = _memberships[index].copyWith(status: status);
    _memberships[index] = updated;
    return updated;
  }

  OrganizationMembership assignRoles({
    required String membershipId,
    required Set<String> roleIds,
  }) {
    final index = _memberships.indexWhere((m) => m.id == membershipId);
    if (index < 0) {
      throw StateError('Membership no encontrada: $membershipId');
    }
    final updated = _memberships[index].copyWith(roleIds: roleIds.toSet());
    _memberships[index] = updated;
    return updated;
  }
}
