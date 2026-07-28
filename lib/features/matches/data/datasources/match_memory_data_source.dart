import '../../domain/entities/match.dart';
import '../mock/mock_matches.dart';

class MatchMemoryDataSource {
  List<Match> _matches = [];

  MatchMemoryDataSource() {
    _matches = List.from(mockMatches);
  }

  Future<List<Match>> getAll() async => List.unmodifiable(_matches);

  Future<Match?> getById(String id) async {
    for (final match in _matches) {
      if (match.id == id) return match;
    }
    return null;
  }

  Future<Match> create(Match match) async {
    _matches.add(match);
    return match;
  }

  Future<Match> update(Match match) async {
    final index = _matches.indexWhere((m) => m.id == match.id);
    if (index != -1) {
      _matches[index] = match;
    }
    return match;
  }

  Future<void> delete(String id) async {
    _matches.removeWhere((m) => m.id == id);
  }
}
