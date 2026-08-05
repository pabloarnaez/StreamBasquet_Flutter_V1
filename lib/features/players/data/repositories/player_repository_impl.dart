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
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<List<Player>> getByTeamId(
    String organizationId,
    String teamId,
  ) async =>
      (await dataSource.getByTeamId(_required(teamId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<Player> create(Player player) => dataSource.create(player);

  @override
  Future<Player> update(Player player) async {
    if (await getById(player.organizationId, player.id) == null)
      throw StateError('Jugador no encontrado en el tenant.');
    return dataSource.update(player);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Jugador no encontrado en el tenant.');
    await dataSource.delete(id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
