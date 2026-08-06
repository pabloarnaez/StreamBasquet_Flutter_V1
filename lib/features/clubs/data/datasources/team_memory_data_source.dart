import '../../domain/entities/team.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../mock/mock_teams.dart';

class TeamMemoryDataSource {
  List<Team> _teams = [];

  TeamMemoryDataSource() {
    _teams = List.from(mockTeams);
  }

  Future<List<Team>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _teams.where((t) => t.organizationId == organizationId),
    );
  }

  Future<Team?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final team in _teams) {
      if (team.id == id && team.organizationId == organizationId) return team;
    }
    if (_teams.any((team) => team.id == id))
      throw const CrossTenantAccessDenied();
    return null;
  }

  Future<List<Team>> getByClubId(String organizationId, String clubId) async {
    requireOrganizationId(organizationId);
    final result = <Team>[];
    for (final team in _teams) {
      if (team.organizationId == organizationId && team.clubId == clubId)
        result.add(team);
    }
    return result;
  }

  Future<Team> create(String organizationId, Team team) async {
    _ensureTenant(organizationId, team);
    _teams.add(team);
    return team;
  }

  Future<Team> update(String organizationId, Team team) async {
    _ensureTenant(organizationId, team);
    final index = _teams.indexWhere(
      (t) => t.id == team.id && t.organizationId == organizationId,
    );
    if (index == -1) throw ResourceNotFoundInTenant('Team', team.id);
    _teams[index] = team;
    return team;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _teams.indexWhere(
      (t) => t.id == id && t.organizationId == organizationId,
    );
    if (index == -1) {
      if (_teams.any((t) => t.id == id)) throw const CrossTenantAccessDenied();
      throw ResourceNotFoundInTenant('Team', id);
    }
    _teams.removeAt(index);
  }

  void _ensureTenant(String organizationId, Team entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
