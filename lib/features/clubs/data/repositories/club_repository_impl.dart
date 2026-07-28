import '../../domain/entities/club.dart';
import '../../domain/repositories/club_repository.dart';
import '../datasources/club_memory_data_source.dart';

class ClubRepositoryImpl implements ClubRepository {
  ClubRepositoryImpl({required this.dataSource});

  final ClubMemoryDataSource dataSource;

  @override
  Future<List<Club>> getAll() => dataSource.getAll();

  @override
  Future<Club?> getById(String id) => dataSource.getById(id);

  @override
  Future<Club> create(Club club) => dataSource.create(club);

  @override
  Future<Club> update(Club club) => dataSource.update(club);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
