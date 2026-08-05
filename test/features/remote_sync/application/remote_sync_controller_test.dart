import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/remote_sync/application/providers/remote_sync_providers.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/in_memory_connectivity_service.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/in_memory_remote_live_match_data_source.dart';
import 'package:stream_basquet/features/remote_sync/data/datasources/sync_outbox_memory_data_source.dart';
import 'package:stream_basquet/features/remote_sync/data/repositories/remote_sync_repository_impl.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';
import 'package:stream_basquet/features/remote_sync/domain/services/sync_services.dart';

import '../remote_sync_test_helper.dart';

void main() {
  late FakeSyncClock clock;
  late InMemoryConnectivityService connectivity;
  late InMemoryRemoteLiveMatchDataSource remote;
  late RemoteSyncRepositoryImpl repository;
  late ProviderContainer container;

  setUp(() async {
    clock = FakeSyncClock(DateTime.utc(2026, 7, 30, 12));
    connectivity = InMemoryConnectivityService();
    remote = InMemoryRemoteLiveMatchDataSource(now: clock.now);
    repository = RemoteSyncRepositoryImpl(
      organizationId: 'org-test',
      localFeed: await seededLocalFeed(),
      remote: remote,
      outbox: SyncOutboxMemoryDataSource(),
      conflictRepository: SyncConflictMemoryDataSource(),
      connectivity: connectivity,
      clock: clock,
      observability: InMemorySyncObservability(),
    );
    container = ProviderContainer(
      overrides: [
        remoteSyncRepositoryProvider.overrideWithValue(repository),
        remoteLiveMatchDataSourceProvider.overrideWithValue(remote),
        connectivityServiceProvider.overrideWithValue(connectivity),
        syncClockProvider.overrideWithValue(clock),
        activeOrganizationIdProvider.overrideWithValue('org-test'),
        activeOrganizationSettingsProvider.overrideWithValue(
          OrganizationSettings(
            organizationId: 'org-test',
            modules: const {OrganizationModule.liveStreaming},
          ),
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('build queda idle y initialize no sincroniza', () async {
    final provider = remoteSyncControllerProvider('match');
    container.listen(provider, (_, _) {});
    expect(
      (await container.read(provider.future)).status,
      RemoteSyncStatus.idle,
    );
    final initialized = await container.read(provider.notifier).initialize();
    expect(initialized.status, RemoteSyncStatus.idle);
    expect(
      (await remote.fetchCursor(
        'org-test',
        'match',
      )).lastAcceptedSourceSequence,
      0,
    );
  });

  test('synchronize online actualiza cursor y pendingCount', () async {
    final provider = remoteSyncControllerProvider('match');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final result = await container.read(provider.notifier).synchronize();
    expect(result.status, RemoteSyncStatus.synchronized);
    expect(result.pendingCount, 0);
    expect(result.remoteSourceSequence, 2);
  });

  test('doble synchronize reutiliza worker', () async {
    final provider = remoteSyncControllerProvider('match');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final controller = container.read(provider.notifier);
    final values = await Future.wait([
      controller.synchronize(),
      controller.synchronize(),
    ]);
    expect(values[0], values[1]);
    expect(await remote.fetchEventsAfter('org-test', 'match', 0), hasLength(1));
  });

  test('offline y cambio de conectividad disparan recuperaciÃ³n', () async {
    final provider = remoteSyncControllerProvider('match');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    await container.read(provider.notifier).initialize();
    final recovered = Completer<RemoteSyncSession>();
    container.listen(provider, (_, next) {
      final value = next.valueOrNull;
      if (value?.status == RemoteSyncStatus.synchronized &&
          !recovered.isCompleted) {
        recovered.complete(value);
      }
    });
    remote.online = false;
    connectivity.setState(RemoteConnectionState.offline);
    final offline = Completer<RemoteSyncSession>();
    container.listen(provider, (_, next) {
      final value = next.valueOrNull;
      if (value?.status == RemoteSyncStatus.offline && !offline.isCompleted) {
        offline.complete(value);
      }
    });
    expect(
      (await offline.future).connectionState,
      RemoteConnectionState.offline,
    );
    remote.online = true;
    connectivity.setState(RemoteConnectionState.online);
    expect((await recovered.future).status, RemoteSyncStatus.synchronized);
  });

  test(
    'pause y resume controlan conexiÃ³n sin mutaciones deportivas',
    () async {
      final provider = remoteSyncControllerProvider('match');
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      final controller = container.read(provider.notifier);
      await controller.initialize();
      await controller.pause();
      expect(container.read(provider).value!.status, RemoteSyncStatus.offline);
      final resumed = await controller.resume();
      expect(resumed.status, RemoteSyncStatus.synchronized);
    },
  );

  test('dispose durante stream cancela sin excepciÃ³n', () async {
    final provider = remoteSyncControllerProvider('match');
    final subscription = container.listen(provider, (_, _) {});
    await container.read(provider.future);
    subscription.close();
    container.dispose();
  });
}
