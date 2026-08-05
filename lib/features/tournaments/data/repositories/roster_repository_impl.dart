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
      (await dataSource.getByTeamId(_required(teamId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<List<Roster>> getBySeasonId(
    String organizationId,
    String seasonId,
  ) async =>
      (await dataSource.getBySeasonId(_required(seasonId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<Roster?> getById(String organizationId, String id) async {
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<Roster?> getActiveRoster(
    String organizationId,
    String teamId,
    String seasonId,
  ) async {
    final item = await dataSource.getActiveRoster(
      _required(teamId),
      _required(seasonId),
    );
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<Roster> create(Roster roster) => dataSource.create(roster);

  @override
  Future<Roster> update(Roster roster) async {
    if (await getById(roster.organizationId, roster.id) == null)
      throw StateError('Plantel no encontrado en el tenant.');
    return dataSource.update(roster);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Plantel no encontrado en el tenant.');
    await dataSource.delete(id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
