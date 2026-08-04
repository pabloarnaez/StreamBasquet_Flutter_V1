import '../../domain/entities/season.dart';
import '../../domain/enums/season_status.dart';
import '../../domain/services/roster_rules.dart';
import '../mock/mock_seasons.dart';

class SeasonMemoryDataSource {
  List<Season> _seasons = [];

  SeasonMemoryDataSource() {
    _seasons = List.from(mockSeasons);
  }

  Future<List<Season>> getAll() async => List.unmodifiable(_seasons);

  Future<List<Season>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _seasons.where((s) => s.organizationId == organizationId),
    );
  }

  Future<Season?> getById(String id) async {
    for (final season in _seasons) {
      if (season.id == id) return season;
    }
    return null;
  }

  Future<Season> create(Season season) async {
    RosterRules.validateSeason(season);
    _seasons.add(season);
    return season;
  }

  Future<Season> update(Season season) async {
    RosterRules.validateSeason(season);
    final index = _seasons.indexWhere((s) => s.id == season.id);
    if (index == -1) {
      throw StateError('Temporada no encontrada.');
    }
    _seasons[index] = season;
    return season;
  }

  Future<void> delete(String id) async {
    final index = _seasons.indexWhere((season) => season.id == id);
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
}
