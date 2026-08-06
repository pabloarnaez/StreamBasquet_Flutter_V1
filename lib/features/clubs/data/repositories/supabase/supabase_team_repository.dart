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
      _datasource.getByClub(organizationId, clubId);

  @override
  Future<Team> create(String organizationId, Team team) =>
      _datasource.insert(organizationId, team);

  @override
  Future<Team> update(String organizationId, Team team) =>
      _datasource.update(organizationId, team.id, team);

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Equipo no encontrado en el tenant.');
    await _datasource.delete(organizationId, id);
  }
}

final supabaseTeamRepositoryProvider = Provider<TeamRepository>((ref) {
  return SupabaseTeamRepository(SupabaseTeamDatasource());
});
