import 'dart:convert';

import '../../../live_match_events/domain/entities/live_match_models.dart';
import '../../domain/entities/remote_sync_models.dart';
import '../../domain/exceptions/remote_sync_exception.dart';

abstract final class RemoteSyncSchema {
  static const int version = 1;
}

class CanonicalJson {
  const CanonicalJson();

  String encode(Object? value) => jsonEncode(_canonicalize(value));

  Object? _canonicalize(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => '$key').toList()..sort();
      return <String, Object?>{
        for (final key in keys) key: _canonicalize(value[key]),
      };
    }
    if (value is Iterable) {
      return value.map(_canonicalize).toList();
    }
    return value;
  }
}

class StableChecksum {
  const StableChecksum({this.canonicalJson = const CanonicalJson()});
  final CanonicalJson canonicalJson;

  String of(Object? value) {
    final bytes = utf8.encode(canonicalJson.encode(value));
    var hash = BigInt.parse('14695981039346656037');
    final prime = BigInt.from(1099511628211);
    final mask = BigInt.parse('18446744073709551615');
    for (final byte in bytes) {
      hash = ((hash ^ BigInt.from(byte)) * prime) & mask;
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }
}

class PublicMatchEventSerializer {
  const PublicMatchEventSerializer();

  Map<String, Object?> encode(PublicMatchEvent event) => {
    'schemaVersion': RemoteSyncSchema.version,
    'organizationId': event.organizationId,
    'id': event.id,
    'matchId': event.matchId,
    'sourceEventId': event.sourceEventId,
    'sourceSequence': event.sourceSequence,
    'publicSequence': event.publicSequence,
    'type': event.type.name,
    'teamId': event.teamId,
    'playerId': event.playerId,
    'value': event.value,
    'period': event.period,
    'gameClockRemainingMs': event.gameClockRemaining.inMilliseconds,
    'occurredAt': event.occurredAt.toUtc().toIso8601String(),
    'payload': event.payload,
    'status': event.status.name,
  };

  PublicMatchEvent decode(Map<String, Object?> json) {
    _validateVersion(json);
    return PublicMatchEvent(
      id: _string(json, 'id'),
      organizationId: _string(json, 'organizationId'),
      matchId: _string(json, 'matchId'),
      sourceEventId: _string(json, 'sourceEventId'),
      sourceSequence: _int(json, 'sourceSequence'),
      publicSequence: _int(json, 'publicSequence'),
      type: PublicMatchEventType.values.byName(_string(json, 'type')),
      teamId: json['teamId'] as String?,
      playerId: json['playerId'] as String?,
      value: json['value'] as int?,
      period: _int(json, 'period'),
      gameClockRemaining: Duration(
        milliseconds: _int(json, 'gameClockRemainingMs'),
      ),
      occurredAt: DateTime.parse(_string(json, 'occurredAt')),
      payload: _map(json, 'payload'),
      status: PublicMatchEventStatus.values.byName(_string(json, 'status')),
    );
  }
}

class PublicMatchSnapshotSerializer {
  const PublicMatchSnapshotSerializer();

  Map<String, Object?> encode(PublicMatchSnapshot value) => {
    'schemaVersion': RemoteSyncSchema.version,
    'organizationId': value.organizationId,
    'matchId': value.matchId,
    'status': value.status.name,
    'homeTeam': _encodeTeam(value.homeTeam),
    'awayTeam': _encodeTeam(value.awayTeam),
    'scoreboard': {
      'homeScore': value.scoreboard.homeScore,
      'awayScore': value.scoreboard.awayScore,
      'period': value.scoreboard.period,
      'possessionTeamId': value.scoreboard.possessionTeamId,
    },
    'clock': {
      'remainingMs': value.clock.remaining.inMilliseconds,
      'isRunning': value.clock.isRunning,
    },
    'lastSourceSequence': value.lastSourceSequence,
    'generatedAt': value.generatedAt.toUtc().toIso8601String(),
  };

  PublicMatchSnapshot decode(Map<String, Object?> json) {
    _validateVersion(json);
    final scoreboard = _map(json, 'scoreboard');
    final clock = _map(json, 'clock');
    return PublicMatchSnapshot(
      organizationId: _string(json, 'organizationId'),
      matchId: _string(json, 'matchId'),
      status: LiveMatchFeedStatus.values.byName(_string(json, 'status')),
      homeTeam: _decodeTeam(_map(json, 'homeTeam')),
      awayTeam: _decodeTeam(_map(json, 'awayTeam')),
      scoreboard: PublicScoreboardState(
        homeScore: _int(scoreboard, 'homeScore'),
        awayScore: _int(scoreboard, 'awayScore'),
        period: _int(scoreboard, 'period'),
        possessionTeamId: scoreboard['possessionTeamId'] as String?,
      ),
      clock: PublicGameClockState(
        remaining: Duration(milliseconds: _int(clock, 'remainingMs')),
        isRunning: clock['isRunning']! as bool,
      ),
      lastSourceSequence: _int(json, 'lastSourceSequence'),
      generatedAt: DateTime.parse(_string(json, 'generatedAt')),
    );
  }

  Map<String, Object?> _encodeTeam(PublicTeamState team) => {
    'id': team.id,
    'name': team.name,
    'score': team.score,
    'teamFouls': team.teamFouls,
    'timeoutsRemaining': team.timeoutsRemaining,
    'players':
        team.players
            .map(
              (player) => {
                'playerId': player.playerId,
                'name': player.name,
                'jerseyNumber': player.jerseyNumber,
                'isCaptain': player.isCaptain,
              },
            )
            .toList(),
  };

  PublicTeamState _decodeTeam(Map<String, Object?> json) => PublicTeamState(
    id: _string(json, 'id'),
    name: _string(json, 'name'),
    score: _int(json, 'score'),
    teamFouls: _int(json, 'teamFouls'),
    timeoutsRemaining: _int(json, 'timeoutsRemaining'),
    players:
        (json['players']! as List)
            .map((raw) => Map<String, Object?>.from(raw! as Map))
            .map(
              (player) => PublicPlayerSnapshot(
                playerId: _string(player, 'playerId'),
                name: _string(player, 'name'),
                jerseyNumber: player['jerseyNumber'] as int?,
                isCaptain: player['isCaptain']! as bool,
              ),
            )
            .toList(),
  );
}

class SyncEnvelopeFactory {
  const SyncEnvelopeFactory({
    this.eventSerializer = const PublicMatchEventSerializer(),
    this.snapshotSerializer = const PublicMatchSnapshotSerializer(),
    this.checksum = const StableChecksum(),
  });
  final PublicMatchEventSerializer eventSerializer;
  final PublicMatchSnapshotSerializer snapshotSerializer;
  final StableChecksum checksum;

  SyncEnvelope forEvent(
    PublicMatchEvent event, {
    required String sourceDeviceId,
    required DateTime createdAt,
  }) {
    final payload = eventSerializer.encode(event);
    return _build(
      matchId: event.matchId,
      identity: event.sourceEventId,
      type: SyncPayloadType.event,
      sourceDeviceId: sourceDeviceId,
      createdAt: createdAt,
      payload: payload,
    );
  }

  SyncEnvelope forSnapshot(
    PublicMatchSnapshot snapshot, {
    required String sourceDeviceId,
    required DateTime createdAt,
  }) {
    final payload = snapshotSerializer.encode(snapshot);
    return _build(
      matchId: snapshot.matchId,
      identity: 'snapshot-${snapshot.lastSourceSequence}',
      type: SyncPayloadType.snapshot,
      sourceDeviceId: sourceDeviceId,
      createdAt: createdAt,
      payload: payload,
    );
  }

  SyncEnvelope _build({
    required String matchId,
    required String identity,
    required SyncPayloadType type,
    required String sourceDeviceId,
    required DateTime createdAt,
    required Map<String, Object?> payload,
  }) {
    final digest = checksum.of(payload);
    final key = '$matchId:${type.name}:$identity';
    return SyncEnvelope(
      schemaVersion: RemoteSyncSchema.version,
      envelopeId: 'sync-$key',
      matchId: matchId,
      sourceDeviceId: sourceDeviceId,
      createdAt: createdAt,
      payloadType: type,
      payload: payload,
      checksum: digest,
      idempotencyKey: key,
    );
  }
}

class SyncEnvelopeSerializer {
  const SyncEnvelopeSerializer({this.checksum = const StableChecksum()});
  final StableChecksum checksum;

  Map<String, Object?> encode(SyncEnvelope envelope) => {
    'schemaVersion': envelope.schemaVersion,
    'envelopeId': envelope.envelopeId,
    'matchId': envelope.matchId,
    'sourceDeviceId': envelope.sourceDeviceId,
    'createdAt': envelope.createdAt.toUtc().toIso8601String(),
    'payloadType': envelope.payloadType.name,
    'payload': envelope.payload,
    'checksum': envelope.checksum,
    'idempotencyKey': envelope.idempotencyKey,
  };

  SyncEnvelope decode(Map<String, Object?> json) {
    _validateVersion(json);
    final payload = _map(json, 'payload');
    final providedChecksum = _string(json, 'checksum');
    if (checksum.of(payload) != providedChecksum) {
      throw const RemoteSyncException(
        'Checksum de envelope inválido.',
        SyncFailureType.conflict,
      );
    }
    return SyncEnvelope(
      schemaVersion: _int(json, 'schemaVersion'),
      envelopeId: _string(json, 'envelopeId'),
      matchId: _string(json, 'matchId'),
      sourceDeviceId: _string(json, 'sourceDeviceId'),
      createdAt: DateTime.parse(_string(json, 'createdAt')),
      payloadType: SyncPayloadType.values.byName(_string(json, 'payloadType')),
      payload: payload,
      checksum: providedChecksum,
      idempotencyKey: _string(json, 'idempotencyKey'),
    );
  }
}

class RemoteSyncCursorSerializer {
  const RemoteSyncCursorSerializer();
  Map<String, Object?> encode(RemoteSyncCursor cursor) => {
    'schemaVersion': RemoteSyncSchema.version,
    'matchId': cursor.matchId,
    'lastAcceptedSourceSequence': cursor.lastAcceptedSourceSequence,
    'lastAcceptedEventId': cursor.lastAcceptedEventId,
    'version': cursor.version,
    'updatedAt': cursor.updatedAt.toUtc().toIso8601String(),
  };
  RemoteSyncCursor decode(Map<String, Object?> json) {
    _validateVersion(json);
    return RemoteSyncCursor(
      matchId: _string(json, 'matchId'),
      lastAcceptedSourceSequence: _int(json, 'lastAcceptedSourceSequence'),
      lastAcceptedEventId: json['lastAcceptedEventId'] as String?,
      version: _int(json, 'version'),
      updatedAt: DateTime.parse(_string(json, 'updatedAt')),
    );
  }
}

void _validateVersion(Map<String, Object?> json) {
  final version = json['schemaVersion'];
  if (version != RemoteSyncSchema.version) {
    throw const RemoteSyncException(
      'Versión de schema no soportada.',
      SyncFailureType.unsupportedVersion,
    );
  }
}

String _string(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw RemoteSyncException(
      'Campo obligatorio inválido: $key.',
      SyncFailureType.permanent,
    );
  }
  return value;
}

int _int(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw RemoteSyncException(
      'Campo obligatorio inválido: $key.',
      SyncFailureType.permanent,
    );
  }
  return value;
}

Map<String, Object?> _map(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! Map) {
    throw RemoteSyncException(
      'Campo obligatorio inválido: $key.',
      SyncFailureType.permanent,
    );
  }
  return Map<String, Object?>.from(jsonDecode(jsonEncode(value))! as Map);
}
