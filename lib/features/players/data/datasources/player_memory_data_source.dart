import '../../domain/entities/player.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../../domain/entities/player_status.dart';
import '../mock/mock_players.dart';

class PlayerMemoryDataSource {
  List<Player> _players = [];

  PlayerMemoryDataSource() {
    _players = List.from(mockPlayers);
  }

  Future<List<Player>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _players.where((p) => p.organizationId == organizationId),
    );
  }

  Future<Player?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final player in _players) {
      if (player.id == id && player.organizationId == organizationId)
        return player;
    }
    if (_players.any((player) => player.id == id))
      throw const CrossTenantAccessDenied();
    return null;
  }

  Future<List<Player>> getByTeamId(String organizationId, String teamId) async {
    requireOrganizationId(organizationId);
    final result = <Player>[];
    for (final player in _players) {
      if (player.organizationId == organizationId && player.teamId == teamId)
        result.add(player);
    }
    return result;
  }

  Future<Player> create(String organizationId, Player player) async {
    _ensureTenant(organizationId, player);
    _players.add(player);
    return player;
  }

  Future<Player> update(String organizationId, Player player) async {
    _ensureTenant(organizationId, player);
    final index = _players.indexWhere(
      (p) => p.id == player.id && p.organizationId == organizationId,
    );
    if (index == -1) throw ResourceNotFoundInTenant('Player', player.id);
    _players[index] = player;
    return player;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _players.indexWhere(
      (p) => p.id == id && p.organizationId == organizationId,
    );
    if (index == -1) {
      if (_players.any((p) => p.id == id))
        throw const CrossTenantAccessDenied();
      throw ResourceNotFoundInTenant('Player', id);
    }
    _players[index] = _players[index].copyWith(status: PlayerStatus.inactivo);
  }

  void _ensureTenant(String organizationId, Player entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
