import '../entities/remote_sync_models.dart';

class RemoteSyncException implements Exception {
  const RemoteSyncException(this.message, this.type);
  final String message;
  final SyncFailureType type;
  bool get retryable =>
      type == SyncFailureType.transient || type == SyncFailureType.timeout;
  @override
  String toString() => message;
}
