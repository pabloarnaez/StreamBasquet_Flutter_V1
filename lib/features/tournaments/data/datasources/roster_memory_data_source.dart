import '../../domain/entities/roster.dart';
import '../../domain/enums/roster_status.dart';
import '../../domain/services/roster_rules.dart';
import '../mock/mock_rosters.dart';

class RosterMemoryDataSource {
  List<Roster> _rosters = [];

  RosterMemoryDataSource() {
    _rosters = List.from(mockRosters);
  }

  Future<List<Roster>> getAll() async => List.unmodifiable(_rosters);

  Future<List<Roster>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _rosters.where((r) => r.organizationId == organizationId),
    );
  }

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
    return RosterRules.activeRosterFor(
      rosters: _rosters,
      teamId: teamId,
      seasonId: seasonId,
    );
  }

  Future<Roster> create(Roster roster) async {
    RosterRules.validateRosterMutation(candidate: roster, rosters: _rosters);
    _rosters.add(roster);
    return roster;
  }

  Future<Roster> update(Roster roster) async {
    final index = _rosters.indexWhere((r) => r.id == roster.id);
    if (index == -1) {
      throw StateError('Plantel no encontrado.');
    }
    RosterRules.validateRosterMutation(
      candidate: roster,
      rosters: _rosters,
      existing: _rosters[index],
    );
    _rosters[index] = roster;
    return roster;
  }

  Future<void> delete(String id) async {
    final index = _rosters.indexWhere((roster) => roster.id == id);
    if (index == -1) {
      throw StateError('Plantel no encontrado.');
    }
    final roster = _rosters[index];
    if (roster.isLocked) {
      throw StateError(
        'Un plantel cerrado o archivado no acepta modificaciones.',
      );
    }
    _rosters[index] = roster.copyWith(
      status: RosterStatus.archived,
      isActive: false,
      updatedAt: DateTime.now(),
    );
  }
}
