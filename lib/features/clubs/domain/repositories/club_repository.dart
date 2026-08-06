import '../entities/club.dart';

abstract class ClubRepository {
  Future<List<Club>> getAllByOrganization(String organizationId);
  Future<Club?> getById(String organizationId, String id);
  Future<Club> create(String organizationId, Club club);
  Future<Club> update(String organizationId, Club club);
  Future<void> delete(String organizationId, String id);
}
