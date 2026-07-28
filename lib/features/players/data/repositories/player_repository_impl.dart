import '../../domain/entities/player.dart';
import '../../domain/repositories/player_repository.dart';
import '../datasources/player_memory_data_source.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  PlayerRepositoryImpl({required this.dataSource});

  final PlayerMemoryDataSource dataSource;

  @override
  Future<List<Player>> getAll() => dataSource.getAll();

  @override
  Future<Player?> getById(String id) => dataSource.getById(id);

  @override
  Future<List<Player>> getByTeamId(String teamId) =>
      dataSource.getByTeamId(teamId);

  @override
  Future<Player> create(Player player) => dataSource.create(player);

  @override
  Future<Player> update(Player player) => dataSource.update(player);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
