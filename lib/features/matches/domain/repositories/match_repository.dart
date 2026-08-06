import '../entities/match.dart';

abstract class MatchRepository {
  Future<List<Match>> getAllByOrganization(String organizationId);
  Future<Match?> getById(String organizationId, String id);
  Future<Match> create(String organizationId, Match match);
  Future<Match> update(String organizationId, Match match);
  Future<void> cancel(String organizationId, String id, String reason);
  Future<void> delete(String organizationId, String id);

  Future<List<Match>> getBySeason(String organizationId, String seasonId);
  Future<List<Match>> getByTeam(String organizationId, String teamId);
  Future<List<Match>> getUpcoming(String organizationId);
  Future<List<Match>> getByStatus(String organizationId, String status);
}
