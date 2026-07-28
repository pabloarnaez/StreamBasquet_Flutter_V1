import '../../domain/entities/match.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_memory_data_source.dart';

class MatchRepositoryImpl implements MatchRepository {
  MatchRepositoryImpl({required this.dataSource});

  final MatchMemoryDataSource dataSource;

  @override
  Future<List<Match>> getAll() => dataSource.getAll();

  @override
  Future<Match?> getById(String id) => dataSource.getById(id);

  @override
  Future<Match> create(Match match) => dataSource.create(match);

  @override
  Future<Match> update(Match match) => dataSource.update(match);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
