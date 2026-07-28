import '../entities/team.dart';

abstract class TeamRepository {
  Future<List<Team>> getAll();
  Future<Team?> getById(String id);
  Future<List<Team>> getByClubId(String clubId);
  Future<Team> create(Team team);
  Future<Team> update(Team team);
  Future<void> delete(String id);
}
