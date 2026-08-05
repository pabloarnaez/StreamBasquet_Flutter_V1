import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/season.dart';

class SupabaseSeasonDatasource extends SupabaseDatasourceHelper<Season> {
  SupabaseSeasonDatasource() : super('seasons');

  Future<List<Season>> getByCompetition(
    String organizationId,
    String competitionId,
  ) => query(
    organizationId: organizationId,
    column: 'competition_id',
    value: competitionId,
  );
}
