import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getAllByOrganization(String organizationId);
  Future<Category?> getById(String organizationId, String id);
  Future<List<Category>> getByClubId(String organizationId, String clubId);
  Future<Category> create(String organizationId, Category category);
  Future<Category> update(String organizationId, Category category);
  Future<void> delete(String organizationId, String id);
}
