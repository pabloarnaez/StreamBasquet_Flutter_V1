import '../../domain/entities/roster_membership.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../mock/mock_roster_memberships.dart';

class RosterMembershipMemoryDataSource {
  List<RosterMembership> _memberships = [];

  RosterMembershipMemoryDataSource() {
    _memberships = List.from(mockRosterMemberships);
  }

  Future<List<RosterMembership>> getByOrganization(
    String organizationId,
  ) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _memberships.where((m) => m.organizationId == organizationId),
    );
  }

  Future<List<RosterMembership>> getByRosterId(
    String organizationId,
    String rosterId,
  ) async {
    requireOrganizationId(organizationId);
    return _memberships
        .where(
          (m) => m.organizationId == organizationId && m.rosterId == rosterId,
        )
        .toList();
  }

  Future<List<RosterMembership>> getByPlayerId(
    String organizationId,
    String playerId,
  ) async {
    requireOrganizationId(organizationId);
    return _memberships
        .where(
          (m) => m.organizationId == organizationId && m.playerId == playerId,
        )
        .toList();
  }

  Future<List<RosterMembership>> getActiveByRosterId(
    String organizationId,
    String rosterId,
  ) async {
    requireOrganizationId(organizationId);
    return _memberships
        .where(
          (membership) =>
              membership.organizationId == organizationId &&
              membership.rosterId == rosterId &&
              membership.isCurrent,
        )
        .toList();
  }

  Future<RosterMembership?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final membership in _memberships) {
      if (membership.id == id && membership.organizationId == organizationId)
        return membership;
    }
    if (_memberships.any((membership) => membership.id == id)) {
      throw const CrossTenantAccessDenied();
    }
    return null;
  }

  Future<RosterMembership> create(
    String organizationId,
    RosterMembership membership,
  ) async {
    _ensureTenant(organizationId, membership);
    membership.validate();
    _memberships.add(membership);
    return membership;
  }

  Future<RosterMembership> update(
    String organizationId,
    RosterMembership membership,
  ) async {
    _ensureTenant(organizationId, membership);
    membership.validate();
    final index = _memberships.indexWhere(
      (m) => m.id == membership.id && m.organizationId == organizationId,
    );
    if (index == -1) {
      throw StateError('Membresía no encontrada.');
    }
    _memberships[index] = membership;
    return membership;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _memberships.indexWhere(
      (membership) =>
          membership.id == id && membership.organizationId == organizationId,
    );
    if (index == -1) {
      throw StateError('Membresía no encontrada.');
    }
    final membership = _memberships[index];
    _memberships[index] = membership.release();
  }

  void _ensureTenant(String organizationId, RosterMembership entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
