import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/team.dart';

class SupabaseTeamDatasource extends SupabaseDatasourceHelper<Team> {
  SupabaseTeamDatasource() : super('teams');

  Future<List<Team>> getByClub(String clubId) =>
      query(column: 'club_id', value: clubId);

  Future<List<Team>> getByOrganization(String organizationId) =>
      query(organizationId: organizationId);
}
