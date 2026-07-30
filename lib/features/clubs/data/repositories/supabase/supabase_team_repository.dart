import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/team.dart';
import '../../../domain/repositories/team_repository.dart';
import '../../datasources/supabase/supabase_team_datasource.dart';

class SupabaseTeamRepository implements TeamRepository {
  SupabaseTeamRepository(this._datasource);

  final SupabaseTeamDatasource _datasource;

  @override
  Future<List<Team>> getAll() => _datasource.getAll();

  @override
  Future<Team?> getById(String id) => _datasource.getById(id);

  @override
  Future<List<Team>> getByClubId(String clubId) =>
      _datasource.getByClub(clubId);

  @override
  Future<Team> create(Team team) => _datasource.insert(team);

  @override
  Future<Team> update(Team team) => _datasource.update(team.id, team);

  @override
  Future<void> delete(String id) => _datasource.delete(id);
}

final supabaseTeamRepositoryProvider = Provider<TeamRepository>((ref) {
  return SupabaseTeamRepository(SupabaseTeamDatasource());
});
