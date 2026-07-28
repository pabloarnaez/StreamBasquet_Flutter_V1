import '../../domain/entities/roster.dart';
import '../mock/mock_rosters.dart';

class RosterMemoryDataSource {
  List<Roster> _rosters = [];

  RosterMemoryDataSource() {
    _rosters = List.from(mockRosters);
  }

  Future<List<Roster>> getAll() async => List.unmodifiable(_rosters);

  Future<List<Roster>> getByTeamId(String teamId) async {
    return _rosters.where((r) => r.teamId == teamId).toList();
  }

  Future<List<Roster>> getBySeasonId(String seasonId) async {
    return _rosters.where((r) => r.seasonId == seasonId).toList();
  }

  Future<Roster?> getById(String id) async {
    for (final roster in _rosters) {
      if (roster.id == id) return roster;
    }
    return null;
  }

  Future<Roster?> getActiveRoster(String teamId, String seasonId) async {
    for (final roster in _rosters) {
      if (roster.teamId == teamId && roster.seasonId == seasonId && roster.status.name == 'active') {
        return roster;
      }
    }
    return null;
  }

  Future<Roster> create(Roster roster) async {
    _rosters.add(roster);
    return roster;
  }

  Future<Roster> update(Roster roster) async {
    final index = _rosters.indexWhere((r) => r.id == roster.id);
    if (index != -1) {
      _rosters[index] = roster;
    }
    return roster;
  }

  Future<void> delete(String id) async {
    _rosters.removeWhere((r) => r.id == id);
  }
}
