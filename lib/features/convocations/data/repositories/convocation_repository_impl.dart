import '../../domain/entities/convocation.dart';
import '../../domain/repositories/convocation_repository.dart';
import '../datasources/convocation_memory_data_source.dart';

class ConvocationRepositoryImpl implements ConvocationRepository {
  const ConvocationRepositoryImpl(this.dataSource);

  final ConvocationMemoryDataSource dataSource;

  @override
  Future<Convocation> create(String organizationId, Convocation convocation) =>
      dataSource.create(organizationId, convocation);

  @override
  Future<List<Convocation>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<List<Convocation>> getByMatch(
    String organizationId,
    String matchId,
  ) async =>
      (await dataSource.getByOrganization(
        _required(organizationId),
      )).where((item) => item.matchId == _required(matchId)).toList();

  @override
  Future<Convocation?> getById(String organizationId, String id) async {
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<Convocation> update(
    String organizationId,
    Convocation convocation,
  ) async {
    if (await getById(organizationId, convocation.id) == null)
      throw StateError('Convocatoria no encontrada en el tenant.');
    return dataSource.update(organizationId, convocation);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
