import '../../domain/entities/player.dart';
import '../../domain/entities/player_status.dart';
import '../mock/mock_players.dart';

class PlayerMemoryDataSource {
  List<Player> _players = [];

  PlayerMemoryDataSource() {
    _players = List.from(mockPlayers);
  }

  Future<List<Player>> getAll() async => List.unmodifiable(_players);

  Future<List<Player>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _players.where((p) => p.organizationId == organizationId),
    );
  }

  Future<Player?> getById(String id) async {
    for (final player in _players) {
      if (player.id == id) return player;
    }
    return null;
  }

  Future<List<Player>> getByTeamId(String teamId) async {
    final result = <Player>[];
    for (final player in _players) {
      if (player.teamId == teamId) result.add(player);
    }
    return result;
  }

  Future<Player> create(Player player) async {
    _players.add(player);
    return player;
  }

  Future<Player> update(Player player) async {
    final index = _players.indexWhere((p) => p.id == player.id);
    if (index != -1) {
      _players[index] = player;
    }
    return player;
  }

  Future<void> delete(String id) async {
    final index = _players.indexWhere((p) => p.id == id);
    if (index != -1) {
      _players[index] = _players[index].copyWith(status: PlayerStatus.inactivo);
    }
  }
}
