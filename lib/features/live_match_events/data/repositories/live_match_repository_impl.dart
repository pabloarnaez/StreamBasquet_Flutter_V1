import '../../../control_table/domain/entities/control_table_models.dart';
import '../../domain/entities/live_match_models.dart';
import '../../domain/repositories/live_match_repository.dart';
import '../datasources/live_match_memory_data_source.dart';

class LiveMatchRepositoryImpl implements LiveMatchRepository {
  const LiveMatchRepositoryImpl(this.dataSource);
  final LiveMatchMemoryDataSource dataSource;

  @override
  Future<List<PublicMatchEvent>> getEventsAfter(
    String matchId,
    int sourceSequence,
  ) => dataSource.getEventsAfter(matchId, sourceSequence);

  @override
  Future<PublicMatchSnapshot?> getSnapshot(String matchId) =>
      dataSource.getSnapshot(matchId);

  @override
  Future<LiveMatchFeed> rebuildFeed(ControlTableSession session) =>
      dataSource.rebuildFeed(session);

  @override
  Stream<LiveMatchFeed?> watchFeed(String matchId) =>
      dataSource.watchFeed(matchId);
}
