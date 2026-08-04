import '../../domain/entities/team.dart';
import '../mock/mock_teams.dart';

class TeamMemoryDataSource {
  List<Team> _teams = [];

  TeamMemoryDataSource() {
    _teams = List.from(mockTeams);
  }

  Future<List<Team>> getAll() async => List.unmodifiable(_teams);

  Future<List<Team>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _teams.where((t) => t.organizationId == organizationId),
    );
  }

  Future<Team?> getById(String id) async {
    for (final team in _teams) {
      if (team.id == id) return team;
    }
    return null;
  }

  Future<List<Team>> getByClubId(String clubId) async {
    final result = <Team>[];
    for (final team in _teams) {
      if (team.clubId == clubId) result.add(team);
    }
    return result;
  }

  Future<Team> create(Team team) async {
    _teams.add(team);
    return team;
  }

  Future<Team> update(Team team) async {
    final index = _teams.indexWhere((t) => t.id == team.id);
    if (index != -1) {
      _teams[index] = team;
    }
    return team;
  }

  Future<void> delete(String id) async {
    _teams.removeWhere((t) => t.id == id);
  }
}
