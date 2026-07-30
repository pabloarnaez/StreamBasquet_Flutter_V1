import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/match.dart';

class SupabaseMatchDatasource extends SupabaseDatasourceHelper<Match> {
  SupabaseMatchDatasource() : super('matches');

  Future<List<Match>> getBySeason(String seasonId) =>
      query(column: 'season_id', value: seasonId);

  Future<List<Match>> getByTeam(String teamId) => query(
        column: 'home_team_id',
        value: teamId,
      );

  Future<List<Match>> getUpcoming() => query(
        orderColumn: 'scheduled_at',
        ascending: true,
      );

  Future<List<Match>> getByStatus(String status) =>
      query(column: 'status', value: status);
}
