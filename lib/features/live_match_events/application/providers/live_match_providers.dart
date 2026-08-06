import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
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
  Future<LiveMatchFeed>? _initializing;
  Future<void>? _subscribing;

  @override
  Future<LiveMatchFeed> build(String matchId) async {
    if (matchId.trim().isEmpty) {
      throw const LiveMatchException('ID de partido inválido.');
    }
    ref.onDispose(() => _subscription?.cancel());
    return initialize();
  }

  Future<LiveMatchFeed> initialize() {
    final pending = _initializing;
    if (pending != null) return pending;
    final operation = _initialize();
    _initializing = operation;
    return operation.whenComplete(() {
      if (identical(_initializing, operation)) {
        _initializing = null;
      }
    });
  }

  Future<LiveMatchFeed> _initialize() async {
    final session = await ref
        .read(controlTableRepositoryProvider)
        .getByMatchId(_tenant(), arg);
    if (session == null) {
      throw const LiveMatchException(
        'La mesa de control todavía no fue creada.',
      );
    }
    await subscribe();
    return ref
        .read(liveMatchRepositoryProvider)
        .rebuildFeed(session.organizationId, session);
  }

  Future<LiveMatchFeed> rebuild() => initialize();

  Future<void> subscribe() {
    final pending = _subscribing;
    if (pending != null) return pending;
    final operation = _replaceSubscription();
    _subscribing = operation;
    return operation.whenComplete(() {
      if (identical(_subscribing, operation)) {
        _subscribing = null;
      }
    });
  }

  Future<void> _replaceSubscription() async {
    await _subscription?.cancel();
    final ready = Completer<void>();
    _subscription = ref
        .read(controlTableRepositoryProvider)
        .watchByMatchId(_tenant(), arg)
        .where((session) => session != null)
        .cast<ControlTableSession>()
        .listen(
          (session) async {
            try {
              final feed = await ref
                  .read(liveMatchRepositoryProvider)
                  .rebuildFeed(session.organizationId, session);
              state = AsyncData(feed);
            } on LiveMatchSequenceGapException catch (error, stackTrace) {
              final current = state.valueOrNull;
              if (current == null) {
                state = AsyncError(error, stackTrace);
                return;
              }
              state = AsyncData(
                LiveMatchFeed(
                  organizationId: current.organizationId,
                  snapshot: current.snapshot,
                  events: current.events,
                  status: LiveMatchFeedStatus.sequenceGap,
                ),
              );
            } catch (error, stackTrace) {
              state = AsyncError(error, stackTrace);
            } finally {
              if (!ready.isCompleted) {
                ready.complete();
              }
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            state = AsyncError(error, stackTrace);
            if (!ready.isCompleted) {
              ready.complete();
            }
          },
        );
    await ready.future;
  }

  String _tenant() =>
      ref.watch(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(initialize);
  }

  Future<void> reconnect() async {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncData(
        LiveMatchFeed(
          organizationId: current.organizationId,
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
  final organizationId =
      ref.watch(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
  return ref
      .watch(liveMatchRepositoryProvider)
      .watchFeed(organizationId, matchId);
});
