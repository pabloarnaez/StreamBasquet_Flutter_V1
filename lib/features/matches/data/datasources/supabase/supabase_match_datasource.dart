import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/match.dart';

class SupabaseMatchDatasource extends SupabaseDatasourceHelper<Match> {
  SupabaseMatchDatasource() : super('matches');

  Future<List<Match>> getBySeason(String organizationId, String seasonId) =>
      query(
        organizationId: organizationId,
        column: 'season_id',
        value: seasonId,
      );

  Future<List<Match>> getByTeam(String organizationId, String teamId) => query(
    organizationId: organizationId,
    column: 'home_team_id',
    value: teamId,
  );

  Future<List<Match>> getUpcoming(String organizationId) => query(
    organizationId: organizationId,
    orderColumn: 'scheduled_at',
    ascending: true,
  );

  Future<List<Match>> getByStatus(String organizationId, String status) =>
      query(organizationId: organizationId, column: 'status', value: status);
}
