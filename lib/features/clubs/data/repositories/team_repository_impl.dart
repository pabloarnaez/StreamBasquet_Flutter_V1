import '../../domain/entities/team.dart';
import '../../domain/repositories/team_repository.dart';
import '../datasources/team_memory_data_source.dart';

class TeamRepositoryImpl implements TeamRepository {
  TeamRepositoryImpl({required this.dataSource});

  final TeamMemoryDataSource dataSource;

  @override
  Future<List<Team>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<Team?> getById(String organizationId, String id) async {
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<List<Team>> getByClubId(String organizationId, String clubId) async =>
      (await dataSource.getByClubId(_required(clubId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<Team> create(Team team) => dataSource.create(team);

  @override
  Future<Team> update(Team team) async {
    if (await getById(team.organizationId, team.id) == null)
      throw StateError('Equipo no encontrado en el tenant.');
    return dataSource.update(team);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Equipo no encontrado en el tenant.');
    await dataSource.delete(id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
