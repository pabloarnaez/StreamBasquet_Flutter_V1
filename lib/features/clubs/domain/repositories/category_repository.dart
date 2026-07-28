import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getAll();
  Future<Category?> getById(String id);
  Future<List<Category>> getByClubId(String clubId);
  Future<Category> create(Category category);
  Future<Category> update(Category category);
  Future<void> delete(String id);
}
