import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/repositories/category_repository.dart';
import '../../datasources/supabase/supabase_category_datasource.dart';

class SupabaseCategoryRepository implements CategoryRepository {
  SupabaseCategoryRepository(this._datasource);

  final SupabaseCategoryDatasource _datasource;

  @override
  Future<List<Category>> getAll() => _datasource.getAll();

  @override
  Future<Category?> getById(String id) => _datasource.getById(id);

  @override
  Future<List<Category>> getByClubId(String clubId) =>
      _datasource.getByClub(clubId);

  @override
  Future<Category> create(Category category) => _datasource.insert(category);

  @override
  Future<Category> update(Category category) =>
      _datasource.update(category.id, category);

  @override
  Future<void> delete(String id) => _datasource.delete(id);
}

final supabaseCategoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return SupabaseCategoryRepository(SupabaseCategoryDatasource());
});
