import '../../domain/entities/match.dart';
import '../../domain/enums/match_status.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_memory_data_source.dart';

class MatchRepositoryImpl implements MatchRepository {
  MatchRepositoryImpl({required this.dataSource});

  final MatchMemoryDataSource dataSource;

  @override
  Future<List<Match>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<Match?> getById(String organizationId, String id) async {
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<Match> create(Match match) => dataSource.create(match);

  @override
  Future<Match> update(Match match) async {
    if (await getById(match.organizationId, match.id) == null)
      throw StateError('Partido no encontrado en el tenant.');
    return dataSource.update(match);
  }

  @override
  Future<void> cancel(String organizationId, String id, String reason) async {
    final match = await getById(organizationId, id);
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
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Partido no encontrado en el tenant.');
    await dataSource.delete(id);
  }

  @override
  Future<List<Match>> getBySeason(
    String organizationId,
    String seasonId,
  ) async =>
      (await dataSource.getBySeason(_required(seasonId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<List<Match>> getByTeam(String organizationId, String teamId) async =>
      (await dataSource.getByTeam(_required(teamId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<List<Match>> getUpcoming(String organizationId) async =>
      (await dataSource.getUpcoming())
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<List<Match>> getByStatus(String organizationId, String status) async =>
      (await dataSource.getByStatus(status))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
