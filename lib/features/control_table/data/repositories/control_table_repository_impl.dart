import '../../domain/entities/control_table_models.dart';
import '../../domain/repositories/control_table_repository.dart';
import '../datasources/control_table_memory_data_source.dart';

class ControlTableRepositoryImpl implements ControlTableRepository {
  const ControlTableRepositoryImpl(this.dataSource);

  final ControlTableMemoryDataSource dataSource;

  @override
  Future<ControlTableSession> createOrGet(
    String organizationId,
    ControlTableSession session,
  ) => dataSource.createOrGet(organizationId, session);

  @override
  Future<ControlTableSession?> getByMatchId(
    String organizationId,
    String matchId,
  ) async {
    _required(organizationId);
    return dataSource.getByMatchId(organizationId, _required(matchId));
  }

  @override
  Future<ControlTableSession> save(
    String organizationId,
    ControlTableSession session,
  ) => dataSource.save(organizationId, session);

  @override
  Stream<ControlTableSession?> watchByMatchId(
    String organizationId,
    String matchId,
  ) {
    _required(organizationId);
    return dataSource.watchByMatchId(organizationId, _required(matchId));
  }

  String _required(String value) {
    if (value.trim().isEmpty) throw ArgumentError.value(value, 'value');
    return value;
  }
}
