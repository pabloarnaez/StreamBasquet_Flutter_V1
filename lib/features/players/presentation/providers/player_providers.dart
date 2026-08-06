import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../organizations/domain/enums/organization_module.dart';

import '../../data/datasources/player_memory_data_source.dart';
import '../../data/repositories/player_repository_impl.dart';
import '../../domain/entities/player.dart';
import '../../domain/repositories/player_repository.dart';

final playerRepositoryProvider = Provider<PlayerRepository>((ref) {
  return PlayerRepositoryImpl(dataSource: PlayerMemoryDataSource());
});

class PlayerListNotifier extends AsyncNotifier<List<Player>> {
  @override
  Future<List<Player>> build() async {
    requireActiveModule(ref, OrganizationModule.players);
    final organizationId = ref.watch(activeOrganizationIdProvider);
    if (organizationId == null) throw StateError('Tenant activo requerido.');
    return ref
        .watch(playerRepositoryProvider)
        .getAllByOrganization(organizationId);
  }

  Future<Player> createPlayer(Player player) async {
    final repo = ref.read(playerRepositoryProvider);
    final created = await repo.create(_activeOrganizationId(), player);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updatePlayer(Player player) async {
    final repo = ref.read(playerRepositoryProvider);
    await repo.update(_activeOrganizationId(), player);
    ref.invalidateSelf();
  }

  Future<void> deletePlayer(String id) async {
    final repo = ref.read(playerRepositoryProvider);
    final organizationId = ref.read(activeOrganizationIdProvider);
    if (organizationId == null) throw StateError('Tenant activo requerido.');
    await repo.delete(organizationId, id);
    ref.invalidateSelf();
  }

  String _activeOrganizationId() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
}

final playerListProvider =
    AsyncNotifierProvider<PlayerListNotifier, List<Player>>(
      PlayerListNotifier.new,
    );

final playersProvider = playerListProvider;
