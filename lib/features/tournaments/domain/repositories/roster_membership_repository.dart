import '../entities/roster_membership.dart';

abstract class RosterMembershipRepository {
  Future<List<RosterMembership>> getAll();
  Future<List<RosterMembership>> getByRosterId(String rosterId);
  Future<List<RosterMembership>> getByPlayerId(String playerId);
  Future<List<RosterMembership>> getActiveByRosterId(String rosterId);
  Future<RosterMembership?> getById(String id);
  Future<RosterMembership> create(RosterMembership membership);
  Future<RosterMembership> update(RosterMembership membership);
  Future<void> delete(String id);
}
