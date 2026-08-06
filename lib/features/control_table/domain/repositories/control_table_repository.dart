import '../entities/control_table_models.dart';

abstract interface class ControlTableRepository {
  Future<ControlTableSession?> getByMatchId(
    String organizationId,
    String matchId,
  );
  Future<ControlTableSession> createOrGet(
    String organizationId,
    ControlTableSession session,
  );
  Future<ControlTableSession> save(
    String organizationId,
    ControlTableSession session,
  );
  Stream<ControlTableSession?> watchByMatchId(
    String organizationId,
    String matchId,
  );
}
