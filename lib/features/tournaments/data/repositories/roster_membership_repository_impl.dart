import '../../domain/entities/roster_membership.dart';
import '../../domain/repositories/roster_membership_repository.dart';
import '../datasources/roster_membership_memory_data_source.dart';

class RosterMembershipRepositoryImpl implements RosterMembershipRepository {
  RosterMembershipRepositoryImpl({required this.dataSource});

  final RosterMembershipMemoryDataSource dataSource;

  @override
  Future<List<RosterMembership>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<List<RosterMembership>> getByRosterId(
    String organizationId,
    String rosterId,
  ) async =>
      (await dataSource.getByRosterId(_required(rosterId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<List<RosterMembership>> getByPlayerId(
    String organizationId,
    String playerId,
  ) async =>
      (await dataSource.getByPlayerId(_required(playerId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<List<RosterMembership>> getActiveByRosterId(
    String organizationId,
    String rosterId,
  ) async =>
      (await dataSource.getActiveByRosterId(_required(rosterId)))
          .where((item) => item.organizationId == _required(organizationId))
          .toList();

  @override
  Future<RosterMembership?> getById(String organizationId, String id) async {
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<RosterMembership> create(RosterMembership membership) =>
      dataSource.create(membership);

  @override
  Future<RosterMembership> update(RosterMembership membership) async {
    if (await getById(membership.organizationId, membership.id) == null)
      throw StateError('Membresía no encontrada en el tenant.');
    return dataSource.update(membership);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Membresía no encontrada en el tenant.');
    await dataSource.delete(id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
