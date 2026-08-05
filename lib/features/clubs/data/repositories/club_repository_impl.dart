import '../../domain/entities/club.dart';
import '../../domain/repositories/club_repository.dart';
import '../datasources/club_memory_data_source.dart';

class ClubRepositoryImpl implements ClubRepository {
  ClubRepositoryImpl({required this.dataSource});

  final ClubMemoryDataSource dataSource;

  @override
  Future<List<Club>> getAllByOrganization(String organizationId) {
    _requireId(organizationId, 'organizationId');
    return dataSource.getByOrganization(organizationId);
  }

  @override
  Future<Club?> getById(String organizationId, String id) async {
    _requireId(organizationId, 'organizationId');
    _requireId(id, 'id');
    final item = await dataSource.getById(id);
    return item?.organizationId == organizationId ? item : null;
  }

  @override
  Future<Club> create(Club club) => dataSource.create(club);

  @override
  Future<Club> update(Club club) async {
    final existing = await getById(club.organizationId, club.id);
    if (existing == null) throw StateError('Club no encontrado en el tenant.');
    return dataSource.update(club);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null) {
      throw StateError('Club no encontrado en el tenant.');
    }
    await dataSource.delete(id);
  }
}

void _requireId(String value, String label) {
  if (value.trim().isEmpty) throw ArgumentError.value(value, label);
}
