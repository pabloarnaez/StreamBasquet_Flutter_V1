import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/category.dart';

class SupabaseCategoryDatasource extends SupabaseDatasourceHelper<Category> {
  SupabaseCategoryDatasource() : super('categories');

  Future<List<Category>> getByClub(String organizationId, String clubId) =>
      query(organizationId: organizationId, column: 'club_id', value: clubId);

  Future<List<Category>> getByOrganization(String organizationId) =>
      query(organizationId: organizationId);
}
