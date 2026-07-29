import '../../domain/entities/roster_membership.dart';
import '../mock/mock_roster_memberships.dart';

class RosterMembershipMemoryDataSource {
  List<RosterMembership> _memberships = [];

  RosterMembershipMemoryDataSource() {
    _memberships = List.from(mockRosterMemberships);
  }

  Future<List<RosterMembership>> getAll() async =>
      List.unmodifiable(_memberships);

  Future<List<RosterMembership>> getByRosterId(String rosterId) async {
    return _memberships.where((m) => m.rosterId == rosterId).toList();
  }

  Future<List<RosterMembership>> getByPlayerId(String playerId) async {
    return _memberships.where((m) => m.playerId == playerId).toList();
  }

  Future<List<RosterMembership>> getActiveByRosterId(String rosterId) async {
    return _memberships
        .where(
          (membership) =>
              membership.rosterId == rosterId && membership.isCurrent,
        )
        .toList();
  }

  Future<RosterMembership?> getById(String id) async {
    for (final membership in _memberships) {
      if (membership.id == id) return membership;
    }
    return null;
  }

  Future<RosterMembership> create(RosterMembership membership) async {
    membership.validate();
    _validateUniqueness(membership);
    _memberships.add(membership);
    return membership;
  }

  Future<RosterMembership> update(RosterMembership membership) async {
    membership.validate();
    final index = _memberships.indexWhere((m) => m.id == membership.id);
    if (index == -1) {
      throw StateError('Membresía no encontrada.');
    }
    _validateUniqueness(membership);
    _memberships[index] = membership;
    return membership;
  }

  Future<void> delete(String id) async {
    final index = _memberships.indexWhere((membership) => membership.id == id);
    if (index == -1) {
      throw StateError('Membresía no encontrada.');
    }
    final membership = _memberships[index];
    _memberships[index] = membership.release();
  }

  void _validateUniqueness(RosterMembership candidate) {
    final duplicatedPlayer = _memberships.any(
      (membership) =>
          membership.id != candidate.id &&
          membership.rosterId == candidate.rosterId &&
          membership.playerId == candidate.playerId,
    );
    if (duplicatedPlayer) {
      throw StateError('El jugador ya pertenece a este plantel.');
    }
    if (candidate.shirtNumber == null) return;
    final duplicatedShirt = _memberships.any(
      (membership) =>
          membership.id != candidate.id &&
          membership.rosterId == candidate.rosterId &&
          membership.shirtNumber == candidate.shirtNumber,
    );
    if (duplicatedShirt) {
      throw StateError('El dorsal ya está asignado en este plantel.');
    }
  }
}
