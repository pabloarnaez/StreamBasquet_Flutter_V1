import '../../domain/entities/roster.dart';
import '../../domain/repositories/roster_repository.dart';
import '../datasources/roster_memory_data_source.dart';

class RosterRepositoryImpl implements RosterRepository {
  RosterRepositoryImpl({required this.dataSource});

  final RosterMemoryDataSource dataSource;

  @override
  Future<List<Roster>> getAll() => dataSource.getAll();

  @override
  Future<List<Roster>> getByTeamId(String teamId) =>
      dataSource.getByTeamId(teamId);

  @override
  Future<List<Roster>> getBySeasonId(String seasonId) =>
      dataSource.getBySeasonId(seasonId);

  @override
  Future<Roster?> getById(String id) => dataSource.getById(id);

  @override
  Future<Roster?> getActiveRoster(String teamId, String seasonId) =>
      dataSource.getActiveRoster(teamId, seasonId);

  @override
  Future<Roster> create(Roster roster) => dataSource.create(roster);

  @override
  Future<Roster> update(Roster roster) => dataSource.update(roster);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
