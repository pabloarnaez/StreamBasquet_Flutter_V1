import '../../domain/entities/season.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../../domain/enums/season_status.dart';
import '../../domain/services/roster_rules.dart';
import '../mock/mock_seasons.dart';

class SeasonMemoryDataSource {
  List<Season> _seasons = [];

  SeasonMemoryDataSource() {
    _seasons = List.from(mockSeasons);
  }

  Future<List<Season>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _seasons.where((s) => s.organizationId == organizationId),
    );
  }

  Future<Season?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final season in _seasons) {
      if (season.id == id && season.organizationId == organizationId)
        return season;
    }
    if (_seasons.any((s) => s.id == id)) throw const CrossTenantAccessDenied();
    return null;
  }

  Future<Season> create(String organizationId, Season season) async {
    _ensureTenant(organizationId, season);
    RosterRules.validateSeason(season);
    _seasons.add(season);
    return season;
  }

  Future<Season> update(String organizationId, Season season) async {
    _ensureTenant(organizationId, season);
    RosterRules.validateSeason(season);
    final index = _seasons.indexWhere(
      (s) => s.id == season.id && s.organizationId == organizationId,
    );
    if (index == -1) {
      throw StateError('Temporada no encontrada.');
    }
    _seasons[index] = season;
    return season;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _seasons.indexWhere(
      (season) => season.id == id && season.organizationId == organizationId,
    );
    if (index == -1) {
      throw StateError('Temporada no encontrada.');
    }
    final season = _seasons[index];
    _seasons[index] = season.copyWith(
      status: SeasonStatus.archived,
      isActive: false,
      updatedAt: DateTime.now(),
    );
  }

  void _ensureTenant(String organizationId, Season entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
