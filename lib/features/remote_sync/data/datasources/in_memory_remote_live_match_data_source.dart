import 'dart:async';

import '../../domain/entities/remote_sync_models.dart';
import '../../domain/exceptions/remote_sync_exception.dart';
import '../../domain/repositories/remote_sync_repositories.dart';
import '../serializers/remote_sync_serializers.dart';
import '../../../../core/errors/tenant_exception.dart';

class InMemoryRemoteLiveMatchDataSource implements RemoteLiveMatchDataSource {
  InMemoryRemoteLiveMatchDataSource({
    DateTime Function()? now,
    Future<void> Function()? logicalLatency,
    this.envelopeSerializer = const SyncEnvelopeSerializer(),
  }) : _now = now ?? DateTime.now,
       _logicalLatency = logicalLatency ?? _noLatency;

  final DateTime Function() _now;
  final Future<void> Function() _logicalLatency;
  final SyncEnvelopeSerializer envelopeSerializer;
  final Map<String, SyncEnvelope> _snapshots = {};
  final Map<String, List<SyncEnvelope>> _events = {};
  final Map<String, RemoteSyncCursor> _cursors = {};
  final Map<String, Map<String, SyncAcknowledgement>> _acknowledgements = {};
  final Map<String, StreamController<RemoteFeedState>> _controllers = {};
  final Set<String> _connected = {};
  final Set<String> _closed = {};
  final Map<String, String> _domainMatchIds = {};

  bool online = true;
  bool failNextRequest = false;
  bool timeoutNextRequest = false;
  bool timeoutAfterAcceptance = false;
  bool rejectNextEvent = false;

  static Future<void> _noLatency() async {}

  void setRemoteCursor(String organizationId, RemoteSyncCursor cursor) {
    final key = _key(organizationId, cursor.matchId);
    _cursors[key] = cursor;
  }

  @override
  Future<void> connect(String organizationId, String matchId) async {
    requireOrganizationId(organizationId);
    await _beforeRequest(matchId);
    _connected.add(_key(organizationId, matchId));
  }

  @override
  Future<void> disconnect(String organizationId, String matchId) async {
    requireOrganizationId(organizationId);
    _connected.remove(_key(organizationId, matchId));
  }

  @override
  Future<SyncAcknowledgement> publishSnapshot(
    String organizationId,
    SyncEnvelope envelope,
  ) async {
    requireOrganizationId(organizationId);
    await _beforeRequest(envelope.matchId);
    final key = _key(organizationId, envelope.matchId);
    _ensureConnected(key);
    _validateEnvelope(envelope, SyncPayloadType.snapshot);
    final duplicate = _existingAcknowledgement(key, envelope);
    if (duplicate != null) return duplicate;
    if (_closed.contains(key)) {
      throw const RemoteSyncException(
        'El partido remoto está cerrado.',
        SyncFailureType.remoteClosed,
      );
    }
    final existing = _snapshots[key];
    if (existing != null &&
        existing.idempotencyKey == envelope.idempotencyKey &&
        existing.checksum != envelope.checksum) {
      throw const RemoteSyncException(
        'Conflicto de checksum para snapshot.',
        SyncFailureType.conflict,
      );
    }
    _snapshots[key] = _copyEnvelope(envelope);
    final cursor = _cursor(key);
    final acknowledgement = SyncAcknowledgement(
      idempotencyKey: envelope.idempotencyKey,
      cursor: cursor,
      duplicate: false,
    );
    _storeAcknowledgement(key, acknowledgement);
    _emit(key);
    await _maybeTimeoutAfterAcceptance();
    return acknowledgement;
  }

  @override
  Future<List<SyncAcknowledgement>> publishEvents(
    String organizationId,
    List<SyncEnvelope> envelopes,
  ) async {
    requireOrganizationId(organizationId);
    if (envelopes.isEmpty) return const [];
    final matchId = envelopes.first.matchId;
    final key = _key(organizationId, matchId);
    await _beforeRequest(matchId);
    _ensureConnected(key);
    if (_closed.contains(key)) {
      throw const RemoteSyncException(
        'El partido remoto está cerrado.',
        SyncFailureType.remoteClosed,
      );
    }
    final acknowledgements = <SyncAcknowledgement>[];
    var previousSequence = -1;
    for (final envelope in envelopes) {
      _validateEnvelope(envelope, SyncPayloadType.event);
      if (envelope.matchId != matchId) {
        throw const RemoteSyncException(
          'Batch con partidos diferentes.',
          SyncFailureType.permanent,
        );
      }
      final sequence = _sourceSequence(envelope);
      if (previousSequence >= sequence) {
        throw const RemoteSyncException(
          'Batch fuera de orden.',
          SyncFailureType.sequenceGap,
        );
      }
      previousSequence = sequence;
      final duplicate = _existingAcknowledgement(key, envelope);
      if (duplicate != null) {
        acknowledgements.add(duplicate);
        continue;
      }
      if (rejectNextEvent) {
        rejectNextEvent = false;
        throw const RemoteSyncException(
          'Evento rechazado por simulación.',
          SyncFailureType.permanent,
        );
      }
      final sameSequence = (_events[key] ?? const []).where(
        (item) => _sourceSequence(item) == sequence,
      );
      if (sameSequence.isNotEmpty) {
        final existing = sameSequence.first;
        if (_sourceEventId(existing) != _sourceEventId(envelope) ||
            existing.checksum != envelope.checksum) {
          throw const RemoteSyncException(
            'Conflicto de evento remoto.',
            SyncFailureType.conflict,
          );
        }
      }
      final cursor = _cursor(key);
      if (sequence < cursor.lastAcceptedSourceSequence) {
        throw const RemoteSyncException(
          'Secuencia anterior al cursor remoto.',
          SyncFailureType.sequenceGap,
        );
      }
      _events.putIfAbsent(key, () => []).add(_copyEnvelope(envelope));
      _events[key]!.sort(
        (a, b) => _sourceSequence(a).compareTo(_sourceSequence(b)),
      );
      final updatedCursor = RemoteSyncCursor(
        matchId: matchId,
        lastAcceptedSourceSequence: sequence,
        lastAcceptedEventId: _sourceEventId(envelope),
        version: cursor.version + 1,
        updatedAt: _now(),
      );
      _cursors[key] = updatedCursor;
      final acknowledgement = SyncAcknowledgement(
        idempotencyKey: envelope.idempotencyKey,
        cursor: updatedCursor,
        duplicate: false,
      );
      _storeAcknowledgement(key, acknowledgement);
      acknowledgements.add(acknowledgement);
      _emit(key);
    }
    await _maybeTimeoutAfterAcceptance();
    return List.unmodifiable(acknowledgements);
  }

  @override
  Future<SyncEnvelope?> fetchSnapshot(
    String organizationId,
    String matchId,
  ) async {
    requireOrganizationId(organizationId);
    await _beforeRequest(matchId);
    final value = _snapshots[_key(organizationId, matchId)];
    return value == null ? null : _copyEnvelope(value);
  }

  @override
  Future<List<SyncEnvelope>> fetchEventsAfter(
    String organizationId,
    String matchId,
    int sourceSequence,
  ) async {
    requireOrganizationId(organizationId);
    await _beforeRequest(matchId);
    return List.unmodifiable(
      (_events[_key(organizationId, matchId)] ?? const <SyncEnvelope>[])
          .where((event) => _sourceSequence(event) > sourceSequence)
          .map(_copyEnvelope),
    );
  }

  @override
  Future<RemoteSyncCursor> fetchCursor(
    String organizationId,
    String matchId,
  ) async {
    requireOrganizationId(organizationId);
    await _beforeRequest(matchId);
    return _cursor(_key(organizationId, matchId));
  }

  @override
  Stream<RemoteFeedState> watchRemoteFeed(
    String organizationId,
    String matchId,
  ) async* {
    requireOrganizationId(organizationId);
    final key = _key(organizationId, matchId);
    yield _state(key);
    yield* _controller(key).stream;
  }

  @override
  Future<void> closeMatch(String organizationId, String matchId) async {
    requireOrganizationId(organizationId);
    await _beforeRequest(matchId);
    final key = _key(organizationId, matchId);
    _ensureConnected(key);
    _closed.add(key);
    _emit(key);
  }

  Future<void> _beforeRequest(String matchId) async {
    if (matchId.trim().isEmpty) {
      throw const RemoteSyncException(
        'ID de partido inválido.',
        SyncFailureType.permanent,
      );
    }
    await _logicalLatency();
    if (!online) {
      throw const RemoteSyncException(
        'Sin conexión remota.',
        SyncFailureType.transient,
      );
    }
    if (failNextRequest) {
      failNextRequest = false;
      throw const RemoteSyncException(
        'Fallo remoto simulado.',
        SyncFailureType.transient,
      );
    }
    if (timeoutNextRequest) {
      timeoutNextRequest = false;
      throw const RemoteSyncException(
        'Timeout remoto simulado.',
        SyncFailureType.timeout,
      );
    }
  }

  Future<void> _maybeTimeoutAfterAcceptance() async {
    if (!timeoutAfterAcceptance) return;
    timeoutAfterAcceptance = false;
    throw const RemoteSyncException(
      'Timeout posterior al acceptance.',
      SyncFailureType.timeout,
    );
  }

  void _ensureConnected(String matchId) {
    if (!_connected.contains(matchId)) {
      throw const RemoteSyncException(
        'Cliente remoto desconectado.',
        SyncFailureType.transient,
      );
    }
  }

  void _validateEnvelope(SyncEnvelope value, SyncPayloadType type) {
    if (value.schemaVersion != RemoteSyncSchema.version) {
      throw const RemoteSyncException(
        'Versión de schema no soportada.',
        SyncFailureType.unsupportedVersion,
      );
    }
    if (value.payloadType != type ||
        value.payload['matchId'] != value.matchId) {
      throw const RemoteSyncException(
        'Envelope incompatible.',
        SyncFailureType.permanent,
      );
    }
    envelopeSerializer.decode(envelopeSerializer.encode(value));
  }

  SyncAcknowledgement? _existingAcknowledgement(
    String key,
    SyncEnvelope envelope,
  ) {
    final existing = _acknowledgements[key]?[envelope.idempotencyKey];
    if (existing == null) return null;
    final stored =
        envelope.payloadType == SyncPayloadType.snapshot
            ? _snapshots[key]
            : (_events[key] ?? const [])
                .where(
                  (event) => event.idempotencyKey == envelope.idempotencyKey,
                )
                .firstOrNull;
    if (stored?.checksum != envelope.checksum) {
      throw const RemoteSyncException(
        'Idempotency key con contenido diferente.',
        SyncFailureType.conflict,
      );
    }
    return SyncAcknowledgement(
      idempotencyKey: existing.idempotencyKey,
      cursor: existing.cursor,
      duplicate: true,
    );
  }

  int _sourceSequence(SyncEnvelope envelope) =>
      envelope.payload['sourceSequence']! as int;
  String _sourceEventId(SyncEnvelope envelope) =>
      envelope.payload['sourceEventId']! as String;

  RemoteSyncCursor _cursor(String matchId) => _cursors.putIfAbsent(
    matchId,
    () => RemoteSyncCursor(
      matchId: _domainMatchIds[matchId] ?? matchId,
      lastAcceptedSourceSequence: 0,
      version: 0,
      updatedAt: _now(),
    ),
  );

  void _storeAcknowledgement(
    String matchId,
    SyncAcknowledgement acknowledgement,
  ) =>
      _acknowledgements.putIfAbsent(matchId, () => {})[acknowledgement
              .idempotencyKey] =
          acknowledgement;

  SyncEnvelope _copyEnvelope(SyncEnvelope value) => envelopeSerializer.decode(
    Map<String, Object?>.from(envelopeSerializer.encode(value)),
  );

  RemoteFeedState _state(String matchId) => RemoteFeedState(
    matchId: _domainMatchIds[matchId] ?? matchId,
    snapshot:
        _snapshots[matchId] == null
            ? null
            : _copyEnvelope(_snapshots[matchId]!),
    events:
        (_events[matchId] ?? const <SyncEnvelope>[])
            .map(_copyEnvelope)
            .toList(),
    cursor: _cursor(matchId),
    closed: _closed.contains(matchId),
  );

  void _emit(String matchId) => _controller(matchId).add(_state(matchId));
  StreamController<RemoteFeedState> _controller(String matchId) =>
      _controllers.putIfAbsent(
        matchId,
        () => StreamController<RemoteFeedState>.broadcast(),
      );

  String _key(String organizationId, String matchId) {
    requireOrganizationId(organizationId);
    final key = '$organizationId::$matchId';
    _domainMatchIds[key] = matchId;
    return key;
  }
}
