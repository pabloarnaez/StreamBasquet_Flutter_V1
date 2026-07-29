import '../entities/match.dart';

abstract class MatchRepository {
  Future<List<Match>> getAll();
  Future<Match?> getById(String id);
  Future<Match> create(Match match);
  Future<Match> update(Match match);
  Future<void> cancel(String id, String reason);
  Future<void> delete(String id);

  Future<List<Match>> getBySeason(String seasonId);
  Future<List<Match>> getByTeam(String teamId);
  Future<List<Match>> getUpcoming();
  Future<List<Match>> getByStatus(String status);
}
