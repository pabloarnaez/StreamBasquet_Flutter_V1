import '../../domain/entities/convocation.dart';
import '../../domain/repositories/convocation_repository.dart';
import '../datasources/convocation_memory_data_source.dart';

class ConvocationRepositoryImpl implements ConvocationRepository {
  const ConvocationRepositoryImpl(this.dataSource);

  final ConvocationMemoryDataSource dataSource;

  @override
  Future<Convocation> create(Convocation convocation) =>
      dataSource.create(convocation);

  @override
  Future<List<Convocation>> getAll() => dataSource.getAll();

  @override
  Future<List<Convocation>> getByMatch(String matchId) async =>
      (await dataSource.getAll())
          .where((item) => item.matchId == matchId)
          .toList();

  @override
  Future<Convocation?> getById(String id) => dataSource.getById(id);

  @override
  Future<Convocation> update(Convocation convocation) =>
      dataSource.update(convocation);
}
