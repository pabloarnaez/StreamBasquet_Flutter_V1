import '../../domain/entities/control_table_models.dart';
import '../../domain/repositories/control_table_repository.dart';
import '../datasources/control_table_memory_data_source.dart';

class ControlTableRepositoryImpl implements ControlTableRepository {
  const ControlTableRepositoryImpl(this.dataSource);

  final ControlTableMemoryDataSource dataSource;

  @override
  Future<ControlTableSession> createOrGet(ControlTableSession session) =>
      dataSource.createOrGet(session);

  @override
  Future<ControlTableSession?> getByMatchId(String matchId) =>
      dataSource.getByMatchId(matchId);

  @override
  Future<ControlTableSession> save(ControlTableSession session) =>
      dataSource.save(session);

  @override
  Stream<ControlTableSession?> watchByMatchId(String matchId) =>
      dataSource.watchByMatchId(matchId);
}
