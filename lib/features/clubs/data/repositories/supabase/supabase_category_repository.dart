import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/repositories/category_repository.dart';
import '../../datasources/supabase/supabase_category_datasource.dart';

class SupabaseCategoryRepository implements CategoryRepository {
  SupabaseCategoryRepository(this._datasource);

  final SupabaseCategoryDatasource _datasource;

  @override
  Future<List<Category>> getAllByOrganization(String organizationId) =>
      _datasource.getByOrganization(organizationId);

  @override
  Future<Category?> getById(String organizationId, String id) =>
      _datasource.getByTenantId(organizationId, id);

  @override
  Future<List<Category>> getByClubId(
    String organizationId,
    String clubId,
  ) async => _datasource.getByClub(organizationId, clubId);

  @override
  Future<Category> create(String organizationId, Category category) =>
      _datasource.insert(organizationId, category);

  @override
  Future<Category> update(String organizationId, Category category) =>
      _datasource.update(organizationId, category.id, category);

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Categoría no encontrada en el tenant.');
    await _datasource.delete(organizationId, id);
  }
}

final supabaseCategoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return SupabaseCategoryRepository(SupabaseCategoryDatasource());
});
