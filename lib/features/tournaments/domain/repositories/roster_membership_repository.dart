import '../entities/roster_membership.dart';

abstract class RosterMembershipRepository {
  Future<List<RosterMembership>> getAllByOrganization(String organizationId);
  Future<List<RosterMembership>> getByRosterId(
    String organizationId,
    String rosterId,
  );
  Future<List<RosterMembership>> getByPlayerId(
    String organizationId,
    String playerId,
  );
  Future<List<RosterMembership>> getActiveByRosterId(
    String organizationId,
    String rosterId,
  );
  Future<RosterMembership?> getById(String organizationId, String id);
  Future<RosterMembership> create(RosterMembership membership);
  Future<RosterMembership> update(RosterMembership membership);
  Future<void> delete(String organizationId, String id);
}
