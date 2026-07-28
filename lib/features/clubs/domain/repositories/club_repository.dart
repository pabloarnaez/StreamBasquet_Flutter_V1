import '../entities/club.dart';

abstract class ClubRepository {
  Future<List<Club>> getAll();
  Future<Club?> getById(String id);
  Future<Club> create(Club club);
  Future<Club> update(Club club);
  Future<void> delete(String id);
}
