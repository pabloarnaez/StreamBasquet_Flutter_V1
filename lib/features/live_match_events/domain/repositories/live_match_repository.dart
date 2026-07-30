import '../../../control_table/domain/entities/control_table_models.dart';
import '../entities/live_match_models.dart';

abstract interface class LiveMatchRepository {
  Future<PublicMatchSnapshot?> getSnapshot(String matchId);
  Future<List<PublicMatchEvent>> getEventsAfter(
    String matchId,
    int sourceSequence,
  );
  Stream<LiveMatchFeed?> watchFeed(String matchId);
  Future<LiveMatchFeed> rebuildFeed(ControlTableSession session);
}
