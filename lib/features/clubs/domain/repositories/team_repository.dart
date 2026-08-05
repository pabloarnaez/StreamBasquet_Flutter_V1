import '../entities/team.dart';

abstract class TeamRepository {
  Future<List<Team>> getAllByOrganization(String organizationId);
  Future<Team?> getById(String organizationId, String id);
  Future<List<Team>> getByClubId(String organizationId, String clubId);
  Future<Team> create(Team team);
  Future<Team> update(Team team);
  Future<void> delete(String organizationId, String id);
}
