import '../../domain/entities/roster.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../../domain/enums/roster_status.dart';
import '../../domain/services/roster_rules.dart';
import '../mock/mock_rosters.dart';

class RosterMemoryDataSource {
  List<Roster> _rosters = [];

  RosterMemoryDataSource() {
    _rosters = List.from(mockRosters);
  }

  Future<List<Roster>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _rosters.where((r) => r.organizationId == organizationId),
    );
  }

  Future<List<Roster>> getByTeamId(String organizationId, String teamId) async {
    requireOrganizationId(organizationId);
    return _rosters
        .where((r) => r.organizationId == organizationId && r.teamId == teamId)
        .toList();
  }

  Future<List<Roster>> getBySeasonId(
    String organizationId,
    String seasonId,
  ) async {
    requireOrganizationId(organizationId);
    return _rosters
        .where(
          (r) => r.organizationId == organizationId && r.seasonId == seasonId,
        )
        .toList();
  }

  Future<Roster?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final roster in _rosters) {
      if (roster.id == id && roster.organizationId == organizationId)
        return roster;
    }
    if (_rosters.any((roster) => roster.id == id)) {
      throw const CrossTenantAccessDenied();
    }
    return null;
  }

  Future<Roster?> getActiveRoster(
    String organizationId,
    String teamId,
    String seasonId,
  ) async {
    requireOrganizationId(organizationId);
    return RosterRules.activeRosterFor(
      rosters:
          _rosters.where((r) => r.organizationId == organizationId).toList(),
      teamId: teamId,
      seasonId: seasonId,
    );
  }

  Future<Roster> create(String organizationId, Roster roster) async {
    _ensureTenant(organizationId, roster);
    RosterRules.validateRosterMutation(candidate: roster, rosters: _rosters);
    _rosters.add(roster);
    return roster;
  }

  Future<Roster> update(String organizationId, Roster roster) async {
    _ensureTenant(organizationId, roster);
    final index = _rosters.indexWhere(
      (r) => r.id == roster.id && r.organizationId == organizationId,
    );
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

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _rosters.indexWhere(
      (roster) => roster.id == id && roster.organizationId == organizationId,
    );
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

  void _ensureTenant(String organizationId, Roster entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
