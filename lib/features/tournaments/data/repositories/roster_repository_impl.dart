import '../../domain/entities/roster.dart';
import '../../domain/repositories/roster_repository.dart';
import '../datasources/roster_memory_data_source.dart';

class RosterRepositoryImpl implements RosterRepository {
  RosterRepositoryImpl({required this.dataSource});

  final RosterMemoryDataSource dataSource;

  @override
  Future<List<Roster>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<List<Roster>> getByTeamId(
    String organizationId,
    String teamId,
  ) async =>
      dataSource.getByTeamId(_required(organizationId), _required(teamId));

  @override
  Future<List<Roster>> getBySeasonId(
    String organizationId,
    String seasonId,
  ) async =>
      dataSource.getBySeasonId(_required(organizationId), _required(seasonId));

  @override
  Future<Roster?> getById(String organizationId, String id) async {
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<Roster?> getActiveRoster(
    String organizationId,
    String teamId,
    String seasonId,
  ) async {
    final item = await dataSource.getActiveRoster(
      _required(organizationId),
      _required(teamId),
      _required(seasonId),
    );
    return item;
  }

  @override
  Future<Roster> create(String organizationId, Roster roster) =>
      dataSource.create(organizationId, roster);

  @override
  Future<Roster> update(String organizationId, Roster roster) async {
    if (await getById(organizationId, roster.id) == null)
      throw StateError('Plantel no encontrado en el tenant.');
    return dataSource.update(organizationId, roster);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Plantel no encontrado en el tenant.');
    await dataSource.delete(organizationId, id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
