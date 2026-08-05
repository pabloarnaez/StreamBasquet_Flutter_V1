import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/roster.dart';

class SupabaseRosterDatasource extends SupabaseDatasourceHelper<Roster> {
  SupabaseRosterDatasource() : super('rosters');

  Future<List<Roster>> getByTeam(String organizationId, String teamId) =>
      query(organizationId: organizationId, column: 'team_id', value: teamId);

  Future<List<Roster>> getBySeason(String organizationId, String seasonId) =>
      query(
        organizationId: organizationId,
        column: 'season_id',
        value: seasonId,
      );
}
