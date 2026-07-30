import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../live_match_events/application/providers/live_match_providers.dart';
import '../../data/datasources/in_memory_connectivity_service.dart';
import '../../data/datasources/in_memory_remote_live_match_data_source.dart';
import '../../data/datasources/sync_outbox_memory_data_source.dart';
import '../../data/repositories/remote_sync_repository_impl.dart';
import '../../domain/entities/remote_sync_models.dart';
import '../../domain/repositories/remote_sync_repositories.dart';
import '../../domain/services/sync_services.dart';

final syncClockProvider = Provider<SyncClock>((ref) => const SystemSyncClock());
final connectivityServiceProvider = Provider<InMemoryConnectivityService>(
  (ref) => InMemoryConnectivityService(),
);
final syncObservabilityProvider = Provider<SyncObservability>(
  (ref) => InMemorySyncObservability(),
);
final remoteLiveMatchDataSourceProvider =
    Provider<InMemoryRemoteLiveMatchDataSource>(
      (ref) => InMemoryRemoteLiveMatchDataSource(
        now: ref.watch(syncClockProvider).now,
      ),
    );
final syncOutboxRepositoryProvider = Provider<SyncOutboxRepository>(
  (ref) => SyncOutboxMemoryDataSource(),
);
final syncConflictRepositoryProvider = Provider<SyncConflictRepository>(
  (ref) => SyncConflictMemoryDataSource(),
);
final remoteSyncRepositoryProvider = Provider<RemoteSyncRepository>(
  (ref) => RemoteSyncRepositoryImpl(
    localFeed: ref.watch(liveMatchRepositoryProvider),
    remote: ref.watch(remoteLiveMatchDataSourceProvider),
    outbox: ref.watch(syncOutboxRepositoryProvider),
    conflictRepository: ref.watch(syncConflictRepositoryProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    clock: ref.watch(syncClockProvider),
    observability: ref.watch(syncObservabilityProvider),
  ),
);

class RemoteSyncController
    extends AutoDisposeFamilyAsyncNotifier<RemoteSyncSession, String> {
  Future<RemoteSyncSession>? _operation;
  StreamSubscription<RemoteConnectionState>? _connectivitySubscription;

  @override
  Future<RemoteSyncSession> build(String matchId) async {
    if (matchId.trim().isEmpty) {
      throw ArgumentError.value(matchId, 'matchId', 'ID inválido');
    }
    final connectivity = ref.watch(connectivityServiceProvider);
    _connectivitySubscription = connectivity.watch().skip(1).listen((
      connection,
    ) async {
      final current = state.valueOrNull;
      if (current == null) return;
      if (connection == RemoteConnectionState.offline) {
        state = AsyncData(
          current.copyWith(
            status: RemoteSyncStatus.offline,
            connectionState: connection,
          ),
        );
      } else {
        await reconnect();
      }
    });
    ref.onDispose(() => _connectivitySubscription?.cancel());
    final existing = await ref
        .read(remoteSyncRepositoryProvider)
        .getStatus(matchId);
    return existing ??
        RemoteSyncSession(
          matchId: matchId,
          status: RemoteSyncStatus.idle,
          localSourceSequence: 0,
          remoteSourceSequence: 0,
          pendingCount: 0,
          failedCount: 0,
          retryCount: 0,
          connectionState: connectivity.current,
        );
  }

  Future<RemoteSyncSession> initialize() =>
      _run(() => ref.read(remoteSyncRepositoryProvider).initialize(arg));

  Future<RemoteSyncSession> synchronize() =>
      _run(() => ref.read(remoteSyncRepositoryProvider).synchronize(arg));

  Future<RemoteSyncSession> retry() =>
      _run(() => ref.read(remoteSyncRepositoryProvider).retryPending(arg));

  Future<RemoteSyncSession> reconnect() => _run(() async {
    await ref.read(remoteLiveMatchDataSourceProvider).connect(arg);
    return ref.read(remoteSyncRepositoryProvider).synchronize(arg);
  });

  Future<RemoteSyncSession> reconcile() => _run(() async {
    await ref.read(remoteSyncRepositoryProvider).reconcile(arg);
    return (await ref.read(remoteSyncRepositoryProvider).getStatus(arg))!;
  });

  Future<void> pause() async {
    await ref.read(remoteSyncRepositoryProvider).disconnect(arg);
    final updated = await ref.read(remoteSyncRepositoryProvider).getStatus(arg);
    if (updated != null) state = AsyncData(updated);
  }

  Future<RemoteSyncSession> resume() => reconnect();

  Future<void> disposeSync() async {
    await _connectivitySubscription?.cancel();
    await ref.read(remoteSyncRepositoryProvider).disconnect(arg);
  }

  Future<RemoteSyncSession> _run(
    Future<RemoteSyncSession> Function() operation,
  ) {
    final pending = _operation;
    if (pending != null) return pending;
    final future = operation();
    _operation = future;
    return future
        .then(
          (value) {
            state = AsyncData(value);
            return value;
          },
          onError: (Object error, StackTrace stackTrace) {
            state = AsyncError(error, stackTrace);
            Error.throwWithStackTrace(error, stackTrace);
          },
        )
        .whenComplete(() {
          if (identical(_operation, future)) _operation = null;
        });
  }
}

final remoteSyncControllerProvider = AsyncNotifierProvider.autoDispose
    .family<RemoteSyncController, RemoteSyncSession, String>(
      RemoteSyncController.new,
    );

final remoteSyncPendingProvider =
    FutureProvider.family<List<PendingSyncOperation>, String>((ref, matchId) {
      ref.watch(remoteSyncControllerProvider(matchId));
      return ref.watch(remoteSyncRepositoryProvider).pendingOperations(matchId);
    });

final remoteSyncConflictsProvider =
    FutureProvider.family<List<SyncConflict>, String>((ref, matchId) {
      ref.watch(remoteSyncControllerProvider(matchId));
      return ref.watch(remoteSyncRepositoryProvider).conflicts(matchId);
    });

final remoteSyncCursorProvider =
    FutureProvider.family<RemoteSyncCursor, String>((ref, matchId) {
      ref.watch(remoteSyncControllerProvider(matchId));
      return ref.watch(remoteSyncRepositoryProvider).remoteCursor(matchId);
    });
