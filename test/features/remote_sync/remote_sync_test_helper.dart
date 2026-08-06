import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/live_match_events/data/datasources/live_match_memory_data_source.dart';
import 'package:stream_basquet/features/live_match_events/data/repositories/live_match_repository_impl.dart';
import 'package:stream_basquet/features/live_match_events/domain/entities/live_match_models.dart';
import 'package:stream_basquet/features/remote_sync/data/serializers/remote_sync_serializers.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';
import 'package:stream_basquet/features/remote_sync/domain/services/sync_services.dart';

import '../live_match_events/live_match_test_helper.dart';

class FakeSyncClock implements SyncClock {
  FakeSyncClock(this.value);
  DateTime value;
  void advance(Duration duration) => value = value.add(duration);
  @override
  DateTime now() => value;
}

Future<LiveMatchRepositoryImpl> seededLocalFeed({
  ControlTableStatus status = ControlTableStatus.running,
  List<MatchEvent>? events,
}) async {
  final repository = LiveMatchRepositoryImpl(
    LiveMatchMemoryDataSource(now: () => DateTime.utc(2026, 7, 30, 12)),
  );
  await repository.rebuildFeed(
    'org-test',
    liveSession(status: status, events: events),
  );
  return repository;
}

PublicMatchEvent publicEvent(
  int sourceSequence, {
  PublicMatchEventType type = PublicMatchEventType.scoreChanged,
}) => PublicMatchEvent(
  id: 'match-public-$sourceSequence',
  organizationId: 'org-test',
  matchId: 'match',
  sourceEventId: 'source-$sourceSequence',
  sourceSequence: sourceSequence,
  publicSequence: sourceSequence,
  type: type,
  period: 1,
  gameClockRemaining: const Duration(minutes: 8),
  occurredAt: DateTime.utc(2026, 7, 30, 12, sourceSequence),
  payload: {'value': sourceSequence},
);

SyncEnvelope eventEnvelope(int sourceSequence, {DateTime? createdAt}) =>
    const SyncEnvelopeFactory().forEvent(
      publicEvent(sourceSequence),
      sourceDeviceId: 'device-test',
      createdAt: createdAt ?? DateTime.utc(2026, 7, 30, 12),
    );

PendingSyncOperation pendingOperation(
  int sourceSequence, {
  SyncOperationStatus status = SyncOperationStatus.pending,
}) {
  final envelope = eventEnvelope(sourceSequence);
  return PendingSyncOperation(
    id: envelope.envelopeId,
    organizationId: 'org-test',
    matchId: 'match',
    type: SyncPayloadType.event,
    sourceEventId: 'source-$sourceSequence',
    sourceSequence: sourceSequence,
    envelope: envelope,
    attempts: 0,
    status: status,
    createdAt: DateTime.utc(2026, 7, 30, 12, sourceSequence),
  );
}
