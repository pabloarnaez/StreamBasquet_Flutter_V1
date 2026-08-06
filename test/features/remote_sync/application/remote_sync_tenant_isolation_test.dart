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
import 'package:stream_basquet/features/remote_sync/domain/services/sync_services.dart';

import '../remote_sync_test_helper.dart';

void main() {
  test(
    'el caché de sync se reconstruye al cambiar el tenant y nunca devuelve el '
    'de otro tenant',
    () async {
      // El tenant activo es mutable para simular el cambio de organización.
      final orgState = StateProvider<String?>((_) => 'org-a');
      final clock = FakeSyncClock(DateTime.utc(2026, 7, 30, 12));
      final connectivity = InMemoryConnectivityService();
      final remote = InMemoryRemoteLiveMatchDataSource(now: clock.now);
      final repository = RemoteSyncRepositoryImpl(
        organizationId: 'org-a',
        localFeed: await seededLocalFeed(),
        remote: remote,
        outbox: SyncOutboxMemoryDataSource(),
        conflictRepository: SyncConflictMemoryDataSource(),
        connectivity: connectivity,
        clock: clock,
        observability: InMemorySyncObservability(),
      );
      final containerProvider = ProviderContainer(
        overrides: [
          remoteSyncRepositoryProvider.overrideWithValue(repository),
          remoteLiveMatchDataSourceProvider.overrideWithValue(remote),
          connectivityServiceProvider.overrideWithValue(connectivity),
          syncClockProvider.overrideWithValue(clock),
          activeOrganizationIdProvider.overrideWith(
            (ref) => ref.watch(orgState),
          ),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(
              organizationId: 'org-a',
              modules: const {OrganizationModule.liveStreaming},
            ),
          ),
        ],
      );
      addTearDown(containerProvider.dispose);

      final provider = remoteSyncControllerProvider('match');
      containerProvider.listen(provider, (_, _) {});
      final initial = await containerProvider.read(provider.future);
      expect(initial.organizationId, 'org-a');

      // Cambio de tenant: el provider debe reconstruirse y, al estar atado al
      // repositorio del tenant anterior, quedar en error en lugar de cachear
      // la sesión del tenant viejo.
      containerProvider.read(orgState.notifier).state = 'org-b';
      Object? result;
      try {
        result = await containerProvider.read(provider.future);
      } on Object catch (e) {
        result = e;
      }
      expect(result, isA<StateError>());
    },
  );
}
