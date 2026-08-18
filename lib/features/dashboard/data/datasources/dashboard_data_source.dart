import '../../../audit/domain/entities/audit_entry.dart';
import '../../../convocations/domain/entities/convocation.dart';
import '../../../control_table/domain/entities/control_table_models.dart';
import '../../../matches/domain/entities/match.dart';
import '../../../organizations/domain/enums/organization_module.dart';
import '../../domain/entities/dashboard_sync_status.dart';

/// Fuente de datos del dashboard institucional.
///
/// Cada consulta está acotada al tenant (identificador recibido como primer
/// argumento) y devuelve datos crudos; la agregación vive en
/// `DashboardAggregationService`.
abstract interface class DashboardDataSource {
  /// Offset UTC de la zona horaria local del tenant.
  Duration timeZoneOffset(String organizationId);

  /// Módulos habilitados para el tenant.
  Set<OrganizationModule> enabledModules(String organizationId);

  /// Partidos del tenant (sin filtro de fecha; filtra el servicio).
  Future<List<Match>> matchesByOrganization(String organizationId);

  /// Nombres de equipos por id del tenant.
  Future<Map<String, String>> teamNamesByOrganization(String organizationId);

  /// Estado de la Mesa de Control por partido del tenant.
  Future<Map<String, ControlTableStatus>> controlStatusByMatch(
    String organizationId,
  );

  /// Convocatorias del tenant.
  Future<List<Convocation>> convocationsByOrganization(String organizationId);

  /// Estado de sync/live del tenant.
  Future<DashboardSyncStatus> syncStatusByOrganization(String organizationId);

  /// Entradas de auditoría recientes del tenant (máximo [limit]).
  Future<List<AuditEntry>> auditEntriesByOrganization(
    String organizationId, {
    int limit = 10,
  });

  /// Cantidad de equipos activos del tenant.
  Future<int> activeTeamsByOrganization(String organizationId);

  /// Cantidad de jugadores activos del tenant.
  Future<int> activePlayersByOrganization(String organizationId);
}
