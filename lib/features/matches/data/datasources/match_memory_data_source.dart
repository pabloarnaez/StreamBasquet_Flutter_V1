import '../../domain/entities/match.dart';
import '../mock/mock_matches.dart';

class MatchMemoryDataSource {
  List<Match> _matches = [];

  MatchMemoryDataSource() {
    _matches = List.from(mockMatches);
  }

  Future<List<Match>> getAll() async => List.unmodifiable(_matches);

  Future<List<Match>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _matches.where((m) => m.organizationId == organizationId),
    );
  }

  Future<Match?> getById(String id) async {
    for (final match in _matches) {
      if (match.id == id) return match;
    }
    return null;
  }

  Future<List<Match>> getBySeason(String seasonId) async {
    return _matches.where((m) => m.seasonId == seasonId).toList();
  }

  Future<List<Match>> getByTeam(String teamId) async {
    return _matches
        .where((m) => m.homeTeamId == teamId || m.awayTeamId == teamId)
        .toList();
  }

  Future<List<Match>> getUpcoming() async {
    final now = DateTime.now();
    return _matches
        .where(
          (m) =>
              m.scheduledAt.isAfter(now) &&
              (m.status.name == 'scheduled' || m.status.name == 'postponed'),
        )
        .toList();
  }

  Future<List<Match>> getByStatus(String status) async {
    return _matches.where((m) => m.status.name == status).toList();
  }

  Future<Match> create(Match match) async {
    _matches.add(match);
    return match;
  }

  Future<Match> update(Match match) async {
    final index = _matches.indexWhere((m) => m.id == match.id);
    if (index == -1) {
      throw StateError('Partido no encontrado.');
    }
    _matches[index] = match;
    return match;
  }

  Future<void> delete(String id) async {
    final index = _matches.indexWhere((m) => m.id == id);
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
}
