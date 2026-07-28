import '../entities/player.dart';

abstract class PlayerRepository {
  Future<List<Player>> getAll();
  Future<Player?> getById(String id);
  Future<List<Player>> getByTeamId(String teamId);
  Future<Player> create(Player player);
  Future<Player> update(Player player);
  Future<void> delete(String id);
}
