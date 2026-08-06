import '../../domain/entities/match.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../mock/mock_matches.dart';

class MatchMemoryDataSource {
  List<Match> _matches = [];

  MatchMemoryDataSource() {
    _matches = List.from(mockMatches);
  }

  Future<List<Match>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _matches.where((m) => m.organizationId == organizationId),
    );
  }

  Future<Match?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final match in _matches) {
      if (match.id == id && match.organizationId == organizationId)
        return match;
    }
    if (_matches.any((match) => match.id == id)) {
      throw const CrossTenantAccessDenied();
    }
    return null;
  }

  Future<List<Match>> getBySeason(
    String organizationId,
    String seasonId,
  ) async {
    requireOrganizationId(organizationId);
    return _matches
        .where(
          (m) => m.organizationId == organizationId && m.seasonId == seasonId,
        )
        .toList();
  }

  Future<List<Match>> getByTeam(String organizationId, String teamId) async {
    requireOrganizationId(organizationId);
    return _matches
        .where(
          (m) =>
              m.organizationId == organizationId &&
              (m.homeTeamId == teamId || m.awayTeamId == teamId),
        )
        .toList();
  }

  Future<List<Match>> getUpcoming(String organizationId) async {
    requireOrganizationId(organizationId);
    final now = DateTime.now();
    return _matches
        .where(
          (m) =>
              m.organizationId == organizationId &&
              m.scheduledAt.isAfter(now) &&
              (m.status.name == 'scheduled' || m.status.name == 'postponed'),
        )
        .toList();
  }

  Future<List<Match>> getByStatus(String organizationId, String status) async {
    requireOrganizationId(organizationId);
    return _matches
        .where(
          (m) => m.organizationId == organizationId && m.status.name == status,
        )
        .toList();
  }

  Future<Match> create(String organizationId, Match match) async {
    _ensureTenant(organizationId, match);
    _matches.add(match);
    return match;
  }

  Future<Match> update(String organizationId, Match match) async {
    _ensureTenant(organizationId, match);
    final index = _matches.indexWhere(
      (m) => m.id == match.id && m.organizationId == organizationId,
    );
    if (index == -1) {
      throw StateError('Partido no encontrado.');
    }
    _matches[index] = match;
    return match;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _matches.indexWhere(
      (m) => m.id == id && m.organizationId == organizationId,
    );
    if (index == -1) {
      throw StateError('Partido no encontrado.');
    }
    final match = _matches[index];
    if (match.isCompleted) {
      throw StateError(
        'Un partido finalizado no puede eliminarse físicamente.',
      );
    }
    _matches.removeAt(index);
  }

  void _ensureTenant(String organizationId, Match entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
