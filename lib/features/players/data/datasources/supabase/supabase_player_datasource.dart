import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/player.dart';

class SupabasePlayerDatasource extends SupabaseDatasourceHelper<Player> {
  SupabasePlayerDatasource() : super('players');

  Future<List<Player>> getByTeam(String organizationId, String teamId) =>
      query(organizationId: organizationId, column: 'team_id', value: teamId);
}
