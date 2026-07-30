import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/roster.dart';

class SupabaseRosterDatasource extends SupabaseDatasourceHelper<Roster> {
  SupabaseRosterDatasource() : super('rosters');

  Future<List<Roster>> getByTeam(String teamId) =>
      query(column: 'team_id', value: teamId);

  Future<List<Roster>> getBySeason(String seasonId) =>
      query(column: 'season_id', value: seasonId);
}
