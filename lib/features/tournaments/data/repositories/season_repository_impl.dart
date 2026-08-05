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
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<Season> create(String organizationId, Season season) =>
      dataSource.create(organizationId, season);

  @override
  Future<Season> update(String organizationId, Season season) async {
    if (await getById(organizationId, season.id) == null)
      throw StateError('Temporada no encontrada en el tenant.');
    return dataSource.update(organizationId, season);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Temporada no encontrada en el tenant.');
    await dataSource.delete(organizationId, id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
