import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../control_table/application/providers/control_table_providers.dart';
import '../../../control_table/domain/entities/control_table_models.dart';
import '../../data/datasources/live_match_memory_data_source.dart';
import '../../data/repositories/live_match_repository_impl.dart';
import '../../domain/entities/live_match_models.dart';
import '../../domain/exceptions/live_match_exception.dart';
import '../../domain/repositories/live_match_repository.dart';

final liveMatchDataSourceProvider = Provider<LiveMatchMemoryDataSource>(
  (ref) => LiveMatchMemoryDataSource(),
);

final liveMatchRepositoryProvider = Provider<LiveMatchRepository>(
  (ref) => LiveMatchRepositoryImpl(ref.watch(liveMatchDataSourceProvider)),
);

class LiveMatchController
    extends AutoDisposeFamilyAsyncNotifier<LiveMatchFeed, String> {
  StreamSubscription<ControlTableSession?>? _subscription;

  @override
  Future<LiveMatchFeed> build(String matchId) async {
    if (matchId.trim().isEmpty) {
      throw const LiveMatchException('ID de partido inválido.');
    }
    ref.onDispose(() => _subscription?.cancel());
    return initialize();
  }

  Future<LiveMatchFeed> initialize() async {
    final session = await ref
        .read(controlTableRepositoryProvider)
        .getByMatchId(arg);
    if (session == null) {
      throw const LiveMatchException(
        'La mesa de control todavía no fue creada.',
      );
    }
    await subscribe();
    return ref.read(liveMatchRepositoryProvider).rebuildFeed(session);
  }

  Future<LiveMatchFeed> rebuild() => initialize();

  Future<void> subscribe() async {
    await _subscription?.cancel();
    _subscription = ref
        .read(controlTableRepositoryProvider)
        .watchByMatchId(arg)
        .where((session) => session != null)
        .cast<ControlTableSession>()
        .listen(
          (session) async {
            try {
              final feed = await ref
                  .read(liveMatchRepositoryProvider)
                  .rebuildFeed(session);
              state = AsyncData(feed);
            } catch (error, stackTrace) {
              state = AsyncError(error, stackTrace);
            }
          },
          onError:
              (Object error, StackTrace stackTrace) =>
                  state = AsyncError(error, stackTrace),
        );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(initialize);
  }

  Future<void> reconnect() async {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        LiveMatchFeed(
          snapshot: current.snapshot,
          events: current.events,
          status: LiveMatchFeedStatus.reconnecting,
        ),
      );
    }
    await refresh();
  }
}

final liveMatchControllerProvider = AsyncNotifierProvider.autoDispose
    .family<LiveMatchController, LiveMatchFeed, String>(
      LiveMatchController.new,
    );

final liveMatchFeedProvider = StreamProvider.family<LiveMatchFeed?, String>((
  ref,
  matchId,
) {
  return ref.watch(liveMatchRepositoryProvider).watchFeed(matchId);
});
