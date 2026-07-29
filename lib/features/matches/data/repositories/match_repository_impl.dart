import '../../domain/entities/match.dart';
import '../../domain/enums/match_status.dart';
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
  Future<void> cancel(String id, String reason) async {
    final match = await dataSource.getById(id);
    if (match == null) throw StateError('Partido no encontrado.');
    final updated = match.copyWith(
      status: MatchStatus.cancelled,
      cancelledAt: DateTime.now(),
      cancellationReason: reason,
      updatedAt: DateTime.now(),
    );
    await dataSource.update(updated);
  }

  @override
  Future<void> delete(String id) => dataSource.delete(id);

  @override
  Future<List<Match>> getBySeason(String seasonId) =>
      dataSource.getBySeason(seasonId);

  @override
  Future<List<Match>> getByTeam(String teamId) => dataSource.getByTeam(teamId);

  @override
  Future<List<Match>> getUpcoming() => dataSource.getUpcoming();

  @override
  Future<List<Match>> getByStatus(String status) =>
      dataSource.getByStatus(status);
}
