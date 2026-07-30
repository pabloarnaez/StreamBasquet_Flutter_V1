import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/remote_sync/data/serializers/remote_sync_serializers.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';
import 'package:stream_basquet/features/remote_sync/domain/exceptions/remote_sync_exception.dart';
import 'package:stream_basquet/features/remote_sync/domain/services/remote_sync_reconciler.dart';
import 'package:stream_basquet/features/remote_sync/domain/services/sync_services.dart';

import '../remote_sync_test_helper.dart';

void main() {
  test('envelope mantiene identidad y checksum deterministas', () {
    const factory = SyncEnvelopeFactory();
    final first = factory.forEvent(
      publicEvent(2),
      sourceDeviceId: 'device',
      createdAt: DateTime.utc(2026),
    );
    final second = factory.forEvent(
      publicEvent(2),
      sourceDeviceId: 'device',
      createdAt: DateTime.utc(2027),
    );
    expect(second.envelopeId, first.envelopeId);
    expect(second.idempotencyKey, first.idempotencyKey);
    expect(second.checksum, first.checksum);
  });

  test('checksum no depende del orden de mapas y cambia con contenido', () {
    const checksum = StableChecksum();
    expect(checksum.of({'a': 1, 'b': 2}), checksum.of({'b': 2, 'a': 1}));
    expect(checksum.of({'a': 1}), isNot(checksum.of({'a': 2})));
  });

  test('serialización versionada round trip valida checksum', () {
    const serializer = SyncEnvelopeSerializer();
    final envelope = eventEnvelope(2);
    expect(serializer.decode(serializer.encode(envelope)), envelope);
  });

  test('rechaza versión no soportada y payload incompleto', () {
    const serializer = SyncEnvelopeSerializer();
    final json = serializer.encode(eventEnvelope(2));
    expect(
      () => serializer.decode({...json, 'schemaVersion': 99}),
      throwsA(
        isA<RemoteSyncException>().having(
          (error) => error.type,
          'type',
          SyncFailureType.unsupportedVersion,
        ),
      ),
    );
    expect(
      () => serializer.decode({...json}..remove('payload')),
      throwsA(isA<RemoteSyncException>()),
    );
  });

  test('rechaza checksum manipulado', () {
    const serializer = SyncEnvelopeSerializer();
    final json = serializer.encode(eventEnvelope(2));
    expect(
      () => serializer.decode({...json, 'checksum': 'bad'}),
      throwsA(isA<RemoteSyncException>()),
    );
  });

  test('backoff determinista respeta 0, 1, 2, 4 y 8 segundos', () {
    const policy = RetryPolicy();
    expect([1, 2, 3, 4, 5].map(policy.delayForAttempt), const [
      Duration.zero,
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
    ]);
  });

  test('reconciler clasifica todos los resultados', () {
    const reconciler = RemoteSyncReconciler();
    expect(
      reconciler.compare(
        localSequence: 2,
        remoteSequence: 2,
        remoteClosed: false,
        hasConflict: false,
        hasGap: false,
      ),
      SyncReconciliationResult.inSync,
    );
    expect(
      reconciler.compare(
        localSequence: 3,
        remoteSequence: 2,
        remoteClosed: false,
        hasConflict: false,
        hasGap: false,
      ),
      SyncReconciliationResult.localAhead,
    );
    expect(
      reconciler.compare(
        localSequence: 1,
        remoteSequence: 2,
        remoteClosed: false,
        hasConflict: false,
        hasGap: false,
      ),
      SyncReconciliationResult.remoteAhead,
    );
    expect(
      reconciler.compare(
        localSequence: 1,
        remoteSequence: 1,
        remoteClosed: false,
        hasConflict: true,
        hasGap: false,
      ),
      SyncReconciliationResult.conflict,
    );
  });
}
