import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/club.dart';

class SupabaseClubDatasource extends SupabaseDatasourceHelper<Club> {
  SupabaseClubDatasource() : super('clubs');

  Future<List<Club>> getByOrganization(String organizationId) =>
      query(organizationId: organizationId);
}
