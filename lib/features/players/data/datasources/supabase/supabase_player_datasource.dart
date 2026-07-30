import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/player.dart';

class SupabasePlayerDatasource extends SupabaseDatasourceHelper<Player> {
  SupabasePlayerDatasource() : super('players');

  Future<List<Player>> getByTeam(String teamId) =>
      query(column: 'team_id', value: teamId);
}
