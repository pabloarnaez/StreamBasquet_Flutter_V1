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
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<List<Category>> getByClubId(
    String organizationId,
    String clubId,
  ) async =>
      (await dataSource.getByClubId(_required(clubId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<Category> create(Category category) => dataSource.create(category);

  @override
  Future<Category> update(Category category) async {
    if (await getById(category.organizationId, category.id) == null)
      throw StateError('Categoría no encontrada en el tenant.');
    return dataSource.update(category);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Categoría no encontrada en el tenant.');
    await dataSource.delete(id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
