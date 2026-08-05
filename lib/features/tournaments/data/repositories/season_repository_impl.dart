import '../../domain/entities/season.dart';
import '../../domain/repositories/season_repository.dart';
import '../datasources/season_memory_data_source.dart';

class SeasonRepositoryImpl implements SeasonRepository {
  SeasonRepositoryImpl({required this.dataSource});

  final SeasonMemoryDataSource dataSource;

  @override
  Future<List<Season>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<Season?> getById(String organizationId, String id) async {
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<Season> create(Season season) => dataSource.create(season);

  @override
  Future<Season> update(Season season) async {
    if (await getById(season.organizationId, season.id) == null)
      throw StateError('Temporada no encontrada en el tenant.');
    return dataSource.update(season);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Temporada no encontrada en el tenant.');
    await dataSource.delete(id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
