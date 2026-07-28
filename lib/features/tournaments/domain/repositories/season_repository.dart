import '../entities/season.dart';

abstract class SeasonRepository {
  Future<List<Season>> getAll();
  Future<Season?> getById(String id);
  Future<Season> create(Season season);
  Future<Season> update(Season season);
  Future<void> delete(String id);
}
