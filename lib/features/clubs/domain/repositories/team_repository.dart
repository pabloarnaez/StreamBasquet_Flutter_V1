import '../entities/team.dart';

abstract class TeamRepository {
  Future<List<Team>> getAllByOrganization(String organizationId);
  Future<Team?> getById(String organizationId, String id);
  Future<List<Team>> getByClubId(String organizationId, String clubId);
  Future<Team> create(String organizationId, Team team);
  Future<Team> update(String organizationId, Team team);
  Future<void> delete(String organizationId, String id);
}
