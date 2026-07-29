import '../entities/convocation.dart';

abstract interface class ConvocationRepository {
  Future<List<Convocation>> getAll();
  Future<List<Convocation>> getByMatch(String matchId);
  Future<Convocation?> getById(String id);
  Future<Convocation> create(Convocation convocation);
  Future<Convocation> update(Convocation convocation);
}
