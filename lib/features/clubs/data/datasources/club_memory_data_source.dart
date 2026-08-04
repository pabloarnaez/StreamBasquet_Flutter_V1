import '../../domain/entities/club.dart';
import '../mock/mock_clubs.dart';

class ClubMemoryDataSource {
  List<Club> _clubs = [];

  ClubMemoryDataSource() {
    _clubs = List.from(mockClubs);
  }

  Future<List<Club>> getAll() async => List.unmodifiable(_clubs);

  Future<List<Club>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _clubs.where((c) => c.organizationId == organizationId),
    );
  }

  Future<Club?> getById(String id) async {
    for (final club in _clubs) {
      if (club.id == id) return club;
    }
    return null;
  }

  Future<Club> create(Club club) async {
    _clubs.add(club);
    return club;
  }

  Future<Club> update(Club club) async {
    final index = _clubs.indexWhere((c) => c.id == club.id);
    if (index != -1) {
      _clubs[index] = club;
    }
    return club;
  }

  Future<void> delete(String id) async {
    _clubs.removeWhere((c) => c.id == id);
  }
}
