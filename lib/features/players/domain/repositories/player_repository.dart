import '../entities/player.dart';

abstract class PlayerRepository {
  Future<List<Player>> getAllByOrganization(String organizationId);
  Future<Player?> getById(String organizationId, String id);
  Future<List<Player>> getByTeamId(String organizationId, String teamId);
  Future<Player> create(Player player);
  Future<Player> update(Player player);
  Future<void> delete(String organizationId, String id);
}
