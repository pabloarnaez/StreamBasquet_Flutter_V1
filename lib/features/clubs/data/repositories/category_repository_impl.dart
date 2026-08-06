import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_memory_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({required this.dataSource});

  final CategoryMemoryDataSource dataSource;

  @override
  Future<List<Category>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<Category?> getById(String organizationId, String id) async {
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<List<Category>> getByClubId(
    String organizationId,
    String clubId,
  ) async =>
      dataSource.getByClubId(_required(organizationId), _required(clubId));

  @override
  Future<Category> create(String organizationId, Category category) =>
      dataSource.create(organizationId, category);

  @override
  Future<Category> update(String organizationId, Category category) async {
    if (await getById(organizationId, category.id) == null)
      throw StateError('Categoría no encontrada en el tenant.');
    return dataSource.update(organizationId, category);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Categoría no encontrada en el tenant.');
    await dataSource.delete(organizationId, id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
