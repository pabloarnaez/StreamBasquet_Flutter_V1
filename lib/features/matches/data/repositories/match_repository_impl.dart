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
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<Match> create(String organizationId, Match match) =>
      dataSource.create(organizationId, match);

  @override
  Future<Match> update(String organizationId, Match match) async {
    if (await getById(organizationId, match.id) == null)
      throw StateError('Partido no encontrado en el tenant.');
    return dataSource.update(organizationId, match);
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
    await dataSource.update(organizationId, updated);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Partido no encontrado en el tenant.');
    await dataSource.delete(organizationId, id);
  }

  @override
  Future<List<Match>> getBySeason(
    String organizationId,
    String seasonId,
  ) async =>
      dataSource.getBySeason(_required(organizationId), _required(seasonId));

  @override
  Future<List<Match>> getByTeam(String organizationId, String teamId) async =>
      dataSource.getByTeam(_required(organizationId), _required(teamId));

  @override
  Future<List<Match>> getUpcoming(String organizationId) async =>
      dataSource.getUpcoming(_required(organizationId));

  @override
  Future<List<Match>> getByStatus(String organizationId, String status) async =>
      dataSource.getByStatus(_required(organizationId), status);
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
