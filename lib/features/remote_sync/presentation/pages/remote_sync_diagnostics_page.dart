import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/providers/remote_sync_providers.dart';
import '../../domain/entities/remote_sync_models.dart';
import '../widgets/remote_sync_status_panel.dart';

class RemoteSyncDiagnosticsPage extends ConsumerWidget {
  const RemoteSyncDiagnosticsPage({super.key, required this.matchId});
  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (matchId.trim().isEmpty) {
      return const Scaffold(
        body: SbErrorState(title: 'ID de partido inválido'),
      );
    }
    final pending = ref.watch(remoteSyncPendingProvider(matchId));
    final conflicts = ref.watch(remoteSyncConflictsProvider(matchId));
    final cursor = ref.watch(remoteSyncCursorProvider(matchId));
    final controller = ref.read(remoteSyncControllerProvider(matchId).notifier);
    final organizationId =
        ref
            .watch(remoteSyncControllerProvider(matchId))
            .valueOrNull
            ?.organizationId;
    final remote = ref.read(remoteLiveMatchDataSourceProvider);
    final connectivity = ref.read(connectivityServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Remote Sync Diagnostics')),
      body: ListView(
        children: [
          SbResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RemoteSyncStatusPanel(matchId: matchId, compact: false),
                const SizedBox(height: SbSpacing.lg),
                Wrap(
                  spacing: SbSpacing.sm,
                  runSpacing: SbSpacing.sm,
                  children: [
                    SbPrimaryButton(
                      label: 'Forzar sync',
                      icon: Icons.sync,
                      onPressed: controller.synchronize,
                    ),
                    SbSecondaryButton(
                      label: 'Retry',
                      onPressed: controller.retry,
                    ),
                    SbSecondaryButton(
                      label: 'Offline',
                      onPressed: () {
                        remote.online = false;
                        connectivity.setState(RemoteConnectionState.offline);
                      },
                    ),
                    SbSecondaryButton(
                      label: 'Online',
                      onPressed: () {
                        remote.online = true;
                        connectivity.setState(RemoteConnectionState.online);
                      },
                    ),
                    SbSecondaryButton(
                      label: 'Fallar siguiente',
                      onPressed: () => remote.failNextRequest = true,
                    ),
                    SbSecondaryButton(
                      label: 'Simular gap',
                      onPressed:
                          organizationId == null
                              ? null
                              : () async {
                                final now = ref.read(syncClockProvider).now();
                                remote.setRemoteCursor(
                                  organizationId,
                                  RemoteSyncCursor(
                                    matchId: matchId,
                                    lastAcceptedSourceSequence: 999,
                                    version: 999,
                                    updatedAt: now,
                                  ),
                                );
                                await controller.reconcile();
                              },
                    ),
                    SbTextButton(
                      label: 'Limpiar simulación',
                      onPressed: () {
                        remote
                          ..online = true
                          ..failNextRequest = false
                          ..timeoutNextRequest = false
                          ..timeoutAfterAcceptance = false
                          ..rejectNextEvent = false;
                        connectivity.setState(RemoteConnectionState.online);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: SbSpacing.lg),
                cursor.when(
                  loading: () => const SbLoadingIndicator(compact: true),
                  error: (error, _) => Text('Cursor no disponible: $error'),
                  data:
                      (value) => SbCard(
                        child: Text(
                          'Cursor remoto: ${value.lastAcceptedSourceSequence} '
                          '· versión ${value.version}',
                        ),
                      ),
                ),
                const SizedBox(height: SbSpacing.md),
                _AsyncList(
                  title: 'Outbox',
                  value: pending,
                  itemBuilder:
                      (item) => ListTile(
                        title: Text(item.envelope.idempotencyKey),
                        subtitle: Text(
                          '${item.status.name} · intento ${item.attempts}',
                        ),
                      ),
                ),
                const SizedBox(height: SbSpacing.md),
                _AsyncList(
                  title: 'Conflictos',
                  value: conflicts,
                  itemBuilder:
                      (item) => ListTile(
                        title: Text(item.type.name),
                        subtitle: Text(
                          'local ${item.localSequence} · '
                          'remoto ${item.remoteSequence}',
                        ),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AsyncList<T> extends StatelessWidget {
  const _AsyncList({
    required this.title,
    required this.value,
    required this.itemBuilder,
  });
  final String title;
  final AsyncValue<List<T>> value;
  final Widget Function(T) itemBuilder;
  @override
  Widget build(BuildContext context) => SbCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        value.when(
          loading: () => const SbLoadingIndicator(compact: true),
          error: (error, _) => Text('$error'),
          data:
              (items) =>
                  items.isEmpty
                      ? const Padding(
                        padding: EdgeInsets.all(SbSpacing.md),
                        child: Text('Sin elementos'),
                      )
                      : Column(children: items.map(itemBuilder).toList()),
        ),
      ],
    ),
  );
}
