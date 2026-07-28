import '../../domain/entities/season.dart';
import '../../domain/repositories/season_repository.dart';
import '../datasources/season_memory_data_source.dart';

class SeasonRepositoryImpl implements SeasonRepository {
  SeasonRepositoryImpl({required this.dataSource});

  final SeasonMemoryDataSource dataSource;

  @override
  Future<List<Season>> getAll() => dataSource.getAll();

  @override
  Future<Season?> getById(String id) => dataSource.getById(id);

  @override
  Future<Season> create(Season season) => dataSource.create(season);

  @override
  Future<Season> update(Season season) => dataSource.update(season);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
