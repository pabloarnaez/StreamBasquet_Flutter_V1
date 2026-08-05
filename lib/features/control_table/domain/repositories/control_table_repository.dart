import '../entities/control_table_models.dart';

abstract interface class ControlTableRepository {
  Future<ControlTableSession?> getByMatchId(
    String organizationId,
    String matchId,
  );
  Future<ControlTableSession> createOrGet(ControlTableSession session);
  Future<ControlTableSession> save(ControlTableSession session);
  Stream<ControlTableSession?> watchByMatchId(
    String organizationId,
    String matchId,
  );
}
