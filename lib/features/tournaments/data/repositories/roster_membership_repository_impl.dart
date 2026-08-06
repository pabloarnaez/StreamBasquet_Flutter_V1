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
      dataSource.getByRosterId(_required(organizationId), _required(rosterId));

  @override
  Future<List<RosterMembership>> getByPlayerId(
    String organizationId,
    String playerId,
  ) async =>
      dataSource.getByPlayerId(_required(organizationId), _required(playerId));

  @override
  Future<List<RosterMembership>> getActiveByRosterId(
    String organizationId,
    String rosterId,
  ) async => dataSource.getActiveByRosterId(
    _required(organizationId),
    _required(rosterId),
  );

  @override
  Future<RosterMembership?> getById(String organizationId, String id) async {
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<RosterMembership> create(
    String organizationId,
    RosterMembership membership,
  ) => dataSource.create(organizationId, membership);

  @override
  Future<RosterMembership> update(
    String organizationId,
    RosterMembership membership,
  ) async {
    if (await getById(organizationId, membership.id) == null)
      throw StateError('Membresía no encontrada en el tenant.');
    return dataSource.update(organizationId, membership);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Membresía no encontrada en el tenant.');
    await dataSource.delete(organizationId, id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
