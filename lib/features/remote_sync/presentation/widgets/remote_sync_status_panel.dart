import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/providers/remote_sync_providers.dart';
import '../../domain/entities/remote_sync_models.dart';

class RemoteSyncStatusPanel extends ConsumerWidget {
  const RemoteSyncStatusPanel({
    super.key,
    required this.matchId,
    this.compact = true,
  });
  final String matchId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(remoteSyncControllerProvider(matchId));
    return state.when(
      loading:
          () => const SbLoadingIndicator(
            label: 'Consultando sincronización',
            compact: true,
          ),
      error:
          (error, _) => const SbStatusBadge(
            label: 'Datos temporalmente sin conexión',
            tone: SbStatusTone.warning,
            icon: Icons.cloud_off_outlined,
          ),
      data: (session) {
        final (label, tone, icon) = _presentation(session.status);
        if (compact) {
          return Semantics(
            label: 'Sincronización remota: $label',
            liveRegion: true,
            child: Wrap(
              spacing: SbSpacing.sm,
              runSpacing: SbSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SbStatusBadge(label: label, tone: tone, icon: icon),
                if (session.pendingCount > 0)
                  Text('${session.pendingCount} pendientes'),
              ],
            ),
          );
        }
        return SbCard(
          semanticLabel: 'Estado de sincronización remota',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SbSectionHeader(
                title: 'Remote Sync',
                subtitle: 'Estado técnico de la proyección pública',
                action: SbStatusBadge(label: label, tone: tone, icon: icon),
              ),
              const SizedBox(height: SbSpacing.md),
              Wrap(
                spacing: SbSpacing.lg,
                runSpacing: SbSpacing.sm,
                children: [
                  Text('Local: ${session.localSourceSequence}'),
                  Text('Remoto: ${session.remoteSourceSequence}'),
                  Text('Pendientes: ${session.pendingCount}'),
                  Text('Fallidas: ${session.failedCount}'),
                  Text('Retries: ${session.retryCount}'),
                ],
              ),
              if (session.lastSuccessfulSyncAt != null) ...[
                const SizedBox(height: SbSpacing.sm),
                Text('Último sync: ${session.lastSuccessfulSyncAt}'),
              ],
              if (session.errorCode != null) ...[
                const SizedBox(height: SbSpacing.sm),
                Text('Error: ${session.errorCode}'),
              ],
            ],
          ),
        );
      },
    );
  }

  (String, SbStatusTone, IconData) _presentation(RemoteSyncStatus status) =>
      switch (status) {
        RemoteSyncStatus.idle => (
          'Sin inicializar',
          SbStatusTone.neutral,
          Icons.cloud_outlined,
        ),
        RemoteSyncStatus.connecting => (
          'Reconectando',
          SbStatusTone.info,
          Icons.cloud_sync_outlined,
        ),
        RemoteSyncStatus.syncing => (
          'Sincronizando',
          SbStatusTone.info,
          Icons.sync,
        ),
        RemoteSyncStatus.synchronized => (
          'En vivo',
          SbStatusTone.success,
          Icons.cloud_done_outlined,
        ),
        RemoteSyncStatus.offline => (
          'Datos temporalmente sin conexión',
          SbStatusTone.warning,
          Icons.cloud_off_outlined,
        ),
        RemoteSyncStatus.retryScheduled => (
          'Reconectando',
          SbStatusTone.warning,
          Icons.schedule,
        ),
        RemoteSyncStatus.conflict => (
          'Conflicto de sincronización',
          SbStatusTone.error,
          Icons.sync_problem,
        ),
        RemoteSyncStatus.sequenceGap => (
          'Secuencia incompleta',
          SbStatusTone.error,
          Icons.warning_amber,
        ),
        RemoteSyncStatus.finished => (
          'Finalizado',
          SbStatusTone.neutral,
          Icons.cloud_done,
        ),
        RemoteSyncStatus.error => (
          'Sincronización no disponible',
          SbStatusTone.error,
          Icons.error_outline,
        ),
      };
}
