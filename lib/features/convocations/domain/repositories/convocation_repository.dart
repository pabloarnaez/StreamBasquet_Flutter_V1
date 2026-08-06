import '../entities/convocation.dart';

abstract interface class ConvocationRepository {
  Future<List<Convocation>> getAllByOrganization(String organizationId);
  Future<List<Convocation>> getByMatch(String organizationId, String matchId);
  Future<Convocation?> getById(String organizationId, String id);
  Future<Convocation> create(String organizationId, Convocation convocation);
  Future<Convocation> update(String organizationId, Convocation convocation);
}
