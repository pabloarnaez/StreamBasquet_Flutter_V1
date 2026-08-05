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
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<List<Team>> getByClubId(String organizationId, String clubId) async =>
      dataSource.getByClubId(_required(organizationId), _required(clubId));

  @override
  Future<Team> create(String organizationId, Team team) =>
      dataSource.create(organizationId, team);

  @override
  Future<Team> update(String organizationId, Team team) async {
    if (await getById(organizationId, team.id) == null)
      throw StateError('Equipo no encontrado en el tenant.');
    return dataSource.update(organizationId, team);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Equipo no encontrado en el tenant.');
    await dataSource.delete(organizationId, id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
