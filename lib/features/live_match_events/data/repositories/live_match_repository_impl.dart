import '../../../control_table/domain/entities/control_table_models.dart';
import '../../domain/entities/live_match_models.dart';
import '../../domain/repositories/live_match_repository.dart';
import '../datasources/live_match_memory_data_source.dart';

class LiveMatchRepositoryImpl implements LiveMatchRepository {
  const LiveMatchRepositoryImpl(this.dataSource);
  final LiveMatchMemoryDataSource dataSource;

  @override
  Future<List<PublicMatchEvent>> getEventsAfter(
    String organizationId,
    String matchId,
    int sourceSequence,
  ) => dataSource.getEventsAfter(organizationId, matchId, sourceSequence);

  @override
  Future<PublicMatchSnapshot?> getSnapshot(
    String organizationId,
    String matchId,
  ) => dataSource.getSnapshot(organizationId, matchId);

  @override
  Future<LiveMatchFeed> rebuildFeed(
    String organizationId,
    ControlTableSession session,
  ) => dataSource.rebuildFeed(organizationId, session);

  @override
  Stream<LiveMatchFeed?> watchFeed(String organizationId, String matchId) =>
      dataSource.watchFeed(organizationId, matchId);
}
