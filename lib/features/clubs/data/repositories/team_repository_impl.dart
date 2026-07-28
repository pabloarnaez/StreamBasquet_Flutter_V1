import '../../domain/entities/team.dart';
import '../../domain/repositories/team_repository.dart';
import '../datasources/team_memory_data_source.dart';

class TeamRepositoryImpl implements TeamRepository {
  TeamRepositoryImpl({required this.dataSource});

  final TeamMemoryDataSource dataSource;

  @override
  Future<List<Team>> getAll() => dataSource.getAll();

  @override
  Future<Team?> getById(String id) => dataSource.getById(id);

  @override
  Future<List<Team>> getByClubId(String clubId) =>
      dataSource.getByClubId(clubId);

  @override
  Future<Team> create(Team team) => dataSource.create(team);

  @override
  Future<Team> update(Team team) => dataSource.update(team);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
