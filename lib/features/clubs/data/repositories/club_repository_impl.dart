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
    return dataSource.getById(organizationId, id);
  }

  @override
  Future<Club> create(String organizationId, Club club) =>
      dataSource.create(organizationId, club);

  @override
  Future<Club> update(String organizationId, Club club) async {
    final existing = await getById(organizationId, club.id);
    if (existing == null) throw StateError('Club no encontrado en el tenant.');
    return dataSource.update(organizationId, club);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null) {
      throw StateError('Club no encontrado en el tenant.');
    }
    await dataSource.delete(organizationId, id);
  }
}

void _requireId(String value, String label) {
  if (value.trim().isEmpty) throw ArgumentError.value(value, label);
}
