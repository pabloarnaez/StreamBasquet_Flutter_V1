import '../../domain/entities/roster_membership.dart';
import '../mock/mock_roster_memberships.dart';

class RosterMembershipMemoryDataSource {
  List<RosterMembership> _memberships = [];

  RosterMembershipMemoryDataSource() {
    _memberships = List.from(mockRosterMemberships);
  }

  Future<List<RosterMembership>> getAll() async => List.unmodifiable(_memberships);

  Future<List<RosterMembership>> getByRosterId(String rosterId) async {
    return _memberships.where((m) => m.rosterId == rosterId).toList();
  }

  Future<List<RosterMembership>> getByPlayerId(String playerId) async {
    return _memberships.where((m) => m.playerId == playerId).toList();
  }

  Future<List<RosterMembership>> getActiveByRosterId(String rosterId) async {
    return _memberships.where((m) => m.rosterId == rosterId && m.status.name == 'active').toList();
  }

  Future<RosterMembership?> getById(String id) async {
    for (final membership in _memberships) {
      if (membership.id == id) return membership;
    }
    return null;
  }

  Future<RosterMembership> create(RosterMembership membership) async {
    _memberships.add(membership);
    return membership;
  }

  Future<RosterMembership> update(RosterMembership membership) async {
    final index = _memberships.indexWhere((m) => m.id == membership.id);
    if (index != -1) {
      _memberships[index] = membership;
    }
    return membership;
  }

  Future<void> delete(String id) async {
    _memberships.removeWhere((m) => m.id == id);
  }
}
