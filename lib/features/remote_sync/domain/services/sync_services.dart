import '../entities/remote_sync_models.dart';

abstract interface class SyncClock {
  DateTime now();
}

class SystemSyncClock implements SyncClock {
  const SystemSyncClock();
  @override
  DateTime now() => DateTime.now();
}

abstract interface class ConnectivityService {
  RemoteConnectionState get current;
  Stream<RemoteConnectionState> watch();
}

abstract interface class SyncObservability {
  void record(SyncLogEntry entry);
  List<SyncLogEntry> entriesFor(String matchId);
}

class InMemorySyncObservability implements SyncObservability {
  final List<SyncLogEntry> _entries = [];
  @override
  void record(SyncLogEntry entry) => _entries.add(entry);
  @override
  List<SyncLogEntry> entriesFor(String matchId) =>
      List.unmodifiable(_entries.where((entry) => entry.matchId == matchId));
}

class RetryPolicy {
  const RetryPolicy({this.maxAttempts = 5});
  final int maxAttempts;

  Duration delayForAttempt(int attempt) {
    if (attempt <= 1) return Duration.zero;
    final seconds = 1 << (attempt - 2).clamp(0, 3);
    return Duration(seconds: seconds);
  }
}
