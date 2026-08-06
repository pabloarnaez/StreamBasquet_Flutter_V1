import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/convocation.dart';

class SupabaseConvocationDatasource
    extends SupabaseDatasourceHelper<Convocation> {
  SupabaseConvocationDatasource() : super('convocations');

  Future<List<Convocation>> getByMatch(String organizationId, String matchId) =>
      query(organizationId: organizationId, column: 'match_id', value: matchId);
}
