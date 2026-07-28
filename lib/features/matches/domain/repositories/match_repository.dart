import '../entities/match.dart';

abstract class MatchRepository {
  Future<List<Match>> getAll();
  Future<Match?> getById(String id);
  Future<Match> create(Match match);
  Future<Match> update(Match match);
  Future<void> delete(String id);
}
