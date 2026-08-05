import '../entities/audit_entry.dart';

abstract interface class AuditRepository {
  Future<void> record(AuditEntry entry);
  Future<List<AuditEntry>> getByOrganization(
    String organizationId, {
    int limit = 100,
    int offset = 0,
  });
  Future<List<AuditEntry>> getByAction(
    String organizationId,
    String action, {
    int limit = 100,
  });
}
