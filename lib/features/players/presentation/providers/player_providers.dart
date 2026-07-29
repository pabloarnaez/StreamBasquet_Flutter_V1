import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    return ref.watch(playerRepositoryProvider).getAll();
  }

  Future<Player> createPlayer(Player player) async {
    final repo = ref.read(playerRepositoryProvider);
    final created = await repo.create(player);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updatePlayer(Player player) async {
    final repo = ref.read(playerRepositoryProvider);
    await repo.update(player);
    ref.invalidateSelf();
  }

  Future<void> deletePlayer(String id) async {
    final repo = ref.read(playerRepositoryProvider);
    await repo.delete(id);
    ref.invalidateSelf();
  }
}

final playerListProvider =
    AsyncNotifierProvider<PlayerListNotifier, List<Player>>(
      PlayerListNotifier.new,
    );

final playersProvider = playerListProvider;
