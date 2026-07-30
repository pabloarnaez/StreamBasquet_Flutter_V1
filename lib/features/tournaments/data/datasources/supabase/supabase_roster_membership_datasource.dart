import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/roster_membership.dart';

class SupabaseRosterMembershipDatasource
    extends SupabaseDatasourceHelper<RosterMembership> {
  SupabaseRosterMembershipDatasource() : super('roster_memberships');

  Future<List<RosterMembership>> getByRoster(String rosterId) =>
      query(column: 'roster_id', value: rosterId);

  Future<List<RosterMembership>> getByPlayer(String playerId) =>
      query(column: 'player_id', value: playerId);

  Future<List<RosterMembership>> getActiveByRoster(String rosterId) =>
      query(column: 'roster_id', value: rosterId);
}
