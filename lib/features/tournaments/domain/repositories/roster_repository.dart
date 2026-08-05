import '../entities/roster.dart';

abstract class RosterRepository {
  Future<List<Roster>> getAllByOrganization(String organizationId);
  Future<List<Roster>> getByTeamId(String organizationId, String teamId);
  Future<List<Roster>> getBySeasonId(String organizationId, String seasonId);
  Future<Roster?> getById(String organizationId, String id);
  Future<Roster?> getActiveRoster(
    String organizationId,
    String teamId,
    String seasonId,
  );
  Future<Roster> create(String organizationId, Roster roster);
  Future<Roster> update(String organizationId, Roster roster);
  Future<void> delete(String organizationId, String id);
}
