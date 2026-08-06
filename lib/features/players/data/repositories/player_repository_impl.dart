import '../../domain/entities/player.dart';
import '../../domain/repositories/player_repository.dart';
import '../datasources/player_memory_data_source.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  PlayerRepositoryImpl({required this.dataSource});

  final PlayerMemoryDataSource dataSource;

  @override
  Future<List<Player>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<Player?> getById(String organizationId, String id) async {
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<List<Player>> getByTeamId(
    String organizationId,
    String teamId,
  ) async =>
      dataSource.getByTeamId(_required(organizationId), _required(teamId));

  @override
  Future<Player> create(String organizationId, Player player) =>
      dataSource.create(organizationId, player);

  @override
  Future<Player> update(String organizationId, Player player) async {
    if (await getById(organizationId, player.id) == null)
      throw StateError('Jugador no encontrado en el tenant.');
    return dataSource.update(organizationId, player);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Jugador no encontrado en el tenant.');
    await dataSource.delete(organizationId, id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
