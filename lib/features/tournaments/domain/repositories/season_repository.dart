import '../entities/season.dart';

abstract class SeasonRepository {
  Future<List<Season>> getAllByOrganization(String organizationId);
  Future<Season?> getById(String organizationId, String id);
  Future<Season> create(String organizationId, Season season);
  Future<Season> update(String organizationId, Season season);
  Future<void> delete(String organizationId, String id);
}
