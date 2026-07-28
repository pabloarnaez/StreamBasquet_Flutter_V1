import '../entities/roster.dart';

abstract class RosterRepository {
  Future<List<Roster>> getAll();
  Future<List<Roster>> getByTeamId(String teamId);
  Future<List<Roster>> getBySeasonId(String seasonId);
  Future<Roster?> getById(String id);
  Future<Roster?> getActiveRoster(String teamId, String seasonId);
  Future<Roster> create(Roster roster);
  Future<Roster> update(Roster roster);
  Future<void> delete(String id);
}
