import '../../domain/entities/roster_membership.dart';
import '../../domain/repositories/roster_membership_repository.dart';
import '../datasources/roster_membership_memory_data_source.dart';

class RosterMembershipRepositoryImpl implements RosterMembershipRepository {
  RosterMembershipRepositoryImpl({required this.dataSource});

  final RosterMembershipMemoryDataSource dataSource;

  @override
  Future<List<RosterMembership>> getAll() => dataSource.getAll();

  @override
  Future<List<RosterMembership>> getByRosterId(String rosterId) =>
      dataSource.getByRosterId(rosterId);

  @override
  Future<List<RosterMembership>> getByPlayerId(String playerId) =>
      dataSource.getByPlayerId(playerId);

  @override
  Future<List<RosterMembership>> getActiveByRosterId(String rosterId) =>
      dataSource.getActiveByRosterId(rosterId);

  @override
  Future<RosterMembership?> getById(String id) => dataSource.getById(id);

  @override
  Future<RosterMembership> create(RosterMembership membership) =>
      dataSource.create(membership);

  @override
  Future<RosterMembership> update(RosterMembership membership) =>
      dataSource.update(membership);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
