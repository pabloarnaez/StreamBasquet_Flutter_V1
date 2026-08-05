import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/team.dart';
import '../../../domain/repositories/team_repository.dart';
import '../../datasources/supabase/supabase_team_datasource.dart';

class SupabaseTeamRepository implements TeamRepository {
  SupabaseTeamRepository(this._datasource);

  final SupabaseTeamDatasource _datasource;

  @override
  Future<List<Team>> getAllByOrganization(String organizationId) =>
      _datasource.getByOrganization(organizationId);

  @override
  Future<Team?> getById(String organizationId, String id) =>
      _datasource.getByTenantId(organizationId, id);

  @override
  Future<List<Team>> getByClubId(String organizationId, String clubId) async =>
      (await _datasource.getByClub(
        clubId,
      )).where((item) => item.organizationId == organizationId).toList();

  @override
  Future<Team> create(Team team) => _datasource.insert(team);

  @override
  Future<Team> update(Team team) => _datasource.update(team.id, team);

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Equipo no encontrado en el tenant.');
    await _datasource.delete(id);
  }
}

final supabaseTeamRepositoryProvider = Provider<TeamRepository>((ref) {
  return SupabaseTeamRepository(SupabaseTeamDatasource());
});
