import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

enum RemoteSyncStatus {
  idle,
  connecting,
  syncing,
  synchronized,
  offline,
  retryScheduled,
  conflict,
  sequenceGap,
  finished,
  error,
}

enum SyncOperationStatus { pending, sending, succeeded, failed, retryScheduled }

enum SyncPayloadType { snapshot, event }

enum RemoteConnectionState { online, offline, degraded }

enum SyncConflictType {
  sequenceMismatch,
  eventIdentityMismatch,
  checksumMismatch,
  remoteClosed,
  incompatibleHistory,
  matchMismatch,
}

enum SyncFailureType {
  transient,
  permanent,
  timeout,
  conflict,
  unsupportedVersion,
  remoteClosed,
  sequenceGap,
}

enum SyncReconciliationResult {
  inSync,
  localAhead,
  remoteAhead,
  gapDetected,
  conflict,
  remoteClosed,
}

class SyncEnvelope extends Equatable {
  SyncEnvelope({
    required this.schemaVersion,
    required this.envelopeId,
    required this.matchId,
    required this.sourceDeviceId,
    required this.createdAt,
    required this.payloadType,
    required Map<String, Object?> payload,
    required this.checksum,
    required this.idempotencyKey,
  }) : payload = Map.unmodifiable(payload);

  final int schemaVersion;
  final String envelopeId;
  final String matchId;
  final String sourceDeviceId;
  final DateTime createdAt;
  final SyncPayloadType payloadType;
  final Map<String, Object?> payload;
  final String checksum;
  final String idempotencyKey;

  @override
  List<Object?> get props => [
    schemaVersion,
    envelopeId,
    matchId,
    sourceDeviceId,
    createdAt,
    payloadType,
    payload,
    checksum,
    idempotencyKey,
  ];
}

class PendingSyncOperation extends Equatable {
  PendingSyncOperation({
    required this.id,
    required String organizationId,
    required this.matchId,
    required this.type,
    required this.sourceSequence,
    required this.envelope,
    required this.attempts,
    required this.status,
    required this.createdAt,
    this.sourceEventId,
    this.lastAttemptAt,
    this.nextRetryAt,
    this.lastError,
  }) : organizationId = requireOrganizationId(organizationId);

  final String id;
  final String organizationId;
  final String matchId;
  final SyncPayloadType type;
  final String? sourceEventId;
  final int sourceSequence;
  final SyncEnvelope envelope;
  final int attempts;
  final SyncOperationStatus status;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final DateTime? nextRetryAt;
  final String? lastError;

  PendingSyncOperation copyWith({
    int? attempts,
    SyncOperationStatus? status,
    DateTime? lastAttemptAt,
    DateTime? nextRetryAt,
    String? lastError,
    bool clearRetryAt = false,
    bool clearError = false,
  }) => PendingSyncOperation(
    id: id,
    organizationId: organizationId,
    matchId: matchId,
    type: type,
    sourceEventId: sourceEventId,
    sourceSequence: sourceSequence,
    envelope: envelope,
    attempts: attempts ?? this.attempts,
    status: status ?? this.status,
    createdAt: createdAt,
    lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    nextRetryAt: clearRetryAt ? null : nextRetryAt ?? this.nextRetryAt,
    lastError: clearError ? null : lastError ?? this.lastError,
  );

  @override
  List<Object?> get props => [
    id,
    organizationId,
    matchId,
    type,
    sourceEventId,
    sourceSequence,
    envelope,
    attempts,
    status,
    createdAt,
    lastAttemptAt,
    nextRetryAt,
    lastError,
  ];
}

class RemoteSyncCursor extends Equatable {
  const RemoteSyncCursor({
    required this.matchId,
    required this.lastAcceptedSourceSequence,
    required this.version,
    required this.updatedAt,
    this.lastAcceptedEventId,
  });
  final String matchId;
  final int lastAcceptedSourceSequence;
  final String? lastAcceptedEventId;
  final int version;
  final DateTime updatedAt;
  @override
  List<Object?> get props => [
    matchId,
    lastAcceptedSourceSequence,
    lastAcceptedEventId,
    version,
    updatedAt,
  ];
}

class SyncConflict extends Equatable {
  SyncConflict({
    required String organizationId,
    required this.matchId,
    required this.localSequence,
    required this.remoteSequence,
    required this.type,
    required this.detectedAt,
    required Map<String, Object?> details,
  }) : organizationId = requireOrganizationId(organizationId),
       details = Map.unmodifiable(details);
  final String organizationId;
  final String matchId;
  final int localSequence;
  final int remoteSequence;
  final SyncConflictType type;
  final DateTime detectedAt;
  final Map<String, Object?> details;
  @override
  List<Object?> get props => [
    organizationId,
    matchId,
    localSequence,
    remoteSequence,
    type,
    detectedAt,
    details,
  ];
}

class RemoteSyncSession extends Equatable {
  RemoteSyncSession({
    required String organizationId,
    required this.matchId,
    required this.status,
    required this.localSourceSequence,
    required this.remoteSourceSequence,
    required this.pendingCount,
    required this.failedCount,
    required this.retryCount,
    required this.connectionState,
    this.lastSuccessfulSyncAt,
    this.lastAttemptAt,
    this.errorCode,
    this.closedAt,
  }) : organizationId = requireOrganizationId(organizationId);
  final String organizationId;
  final String matchId;
  final RemoteSyncStatus status;
  final int localSourceSequence;
  final int remoteSourceSequence;
  final int pendingCount;
  final int failedCount;
  final DateTime? lastSuccessfulSyncAt;
  final DateTime? lastAttemptAt;
  final int retryCount;
  final RemoteConnectionState connectionState;
  final String? errorCode;
  final DateTime? closedAt;

  RemoteSyncSession copyWith({
    RemoteSyncStatus? status,
    int? localSourceSequence,
    int? remoteSourceSequence,
    int? pendingCount,
    int? failedCount,
    DateTime? lastSuccessfulSyncAt,
    DateTime? lastAttemptAt,
    int? retryCount,
    RemoteConnectionState? connectionState,
    String? errorCode,
    DateTime? closedAt,
    bool clearError = false,
  }) => RemoteSyncSession(
    organizationId: organizationId,
    matchId: matchId,
    status: status ?? this.status,
    localSourceSequence: localSourceSequence ?? this.localSourceSequence,
    remoteSourceSequence: remoteSourceSequence ?? this.remoteSourceSequence,
    pendingCount: pendingCount ?? this.pendingCount,
    failedCount: failedCount ?? this.failedCount,
    lastSuccessfulSyncAt: lastSuccessfulSyncAt ?? this.lastSuccessfulSyncAt,
    lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
    retryCount: retryCount ?? this.retryCount,
    connectionState: connectionState ?? this.connectionState,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
    closedAt: closedAt ?? this.closedAt,
  );

  @override
  List<Object?> get props => [
    organizationId,
    matchId,
    status,
    localSourceSequence,
    remoteSourceSequence,
    pendingCount,
    failedCount,
    lastSuccessfulSyncAt,
    lastAttemptAt,
    retryCount,
    connectionState,
    errorCode,
    closedAt,
  ];
}

class RemoteFeedState extends Equatable {
  RemoteFeedState({
    required this.matchId,
    required List<SyncEnvelope> events,
    required this.cursor,
    required this.closed,
    this.snapshot,
  }) : events = List.unmodifiable(events);
  final String matchId;
  final SyncEnvelope? snapshot;
  final List<SyncEnvelope> events;
  final RemoteSyncCursor cursor;
  final bool closed;
  @override
  List<Object?> get props => [matchId, snapshot, events, cursor, closed];
}

class SyncAcknowledgement extends Equatable {
  const SyncAcknowledgement({
    required this.idempotencyKey,
    required this.cursor,
    required this.duplicate,
  });
  final String idempotencyKey;
  final RemoteSyncCursor cursor;
  final bool duplicate;
  @override
  List<Object> get props => [idempotencyKey, cursor, duplicate];
}

class SyncLogEntry extends Equatable {
  SyncLogEntry({
    required this.type,
    required this.matchId,
    required this.occurredAt,
    Map<String, Object?> data = const {},
  }) : data = Map.unmodifiable(data);
  final String type;
  final String matchId;
  final DateTime occurredAt;
  final Map<String, Object?> data;
  @override
  List<Object?> get props => [type, matchId, occurredAt, data];
}
