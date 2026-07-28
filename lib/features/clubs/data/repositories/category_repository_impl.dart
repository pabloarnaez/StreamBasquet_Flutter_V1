import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_memory_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({required this.dataSource});

  final CategoryMemoryDataSource dataSource;

  @override
  Future<List<Category>> getAll() => dataSource.getAll();

  @override
  Future<Category?> getById(String id) => dataSource.getById(id);

  @override
  Future<List<Category>> getByClubId(String clubId) =>
      dataSource.getByClubId(clubId);

  @override
  Future<Category> create(Category category) => dataSource.create(category);

  @override
  Future<Category> update(Category category) => dataSource.update(category);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
