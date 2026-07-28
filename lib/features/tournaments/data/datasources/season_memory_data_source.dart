import '../../domain/entities/season.dart';
import '../mock/mock_seasons.dart';

class SeasonMemoryDataSource {
  List<Season> _seasons = [];

  SeasonMemoryDataSource() {
    _seasons = List.from(mockSeasons);
  }

  Future<List<Season>> getAll() async => List.unmodifiable(_seasons);

  Future<Season?> getById(String id) async {
    for (final season in _seasons) {
      if (season.id == id) return season;
    }
    return null;
  }

  Future<Season> create(Season season) async {
    _seasons.add(season);
    return season;
  }

  Future<Season> update(Season season) async {
    final index = _seasons.indexWhere((s) => s.id == season.id);
    if (index != -1) {
      _seasons[index] = season;
    }
    return season;
  }

  Future<void> delete(String id) async {
    _seasons.removeWhere((s) => s.id == id);
  }
}
