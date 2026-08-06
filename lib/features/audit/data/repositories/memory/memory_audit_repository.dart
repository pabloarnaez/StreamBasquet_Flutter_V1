import '../../../domain/entities/audit_entry.dart';
import '../../../domain/repositories/audit_repository.dart';
import '../../datasources/memory/memory_audit_datasource.dart';

class MemoryAuditRepository implements AuditRepository {
  const MemoryAuditRepository(this._datasource);

  final MemoryAuditDatasource _datasource;

  @override
  Future<void> record(AuditEntry entry) async {
    _requireTenant(entry.organizationId);
    _datasource.record(entry);
  }

  @override
  Future<List<AuditEntry>> getByOrganization(
    String organizationId, {
    int limit = 100,
    int offset = 0,
  }) async {
    _requireTenant(organizationId);
    return _datasource
        .getByOrganization(organizationId)
        .skip(offset)
        .take(limit)
        .toList(growable: false);
  }

  @override
  Future<List<AuditEntry>> getByAction(
    String organizationId,
    String action, {
    int limit = 100,
  }) async {
    _requireTenant(organizationId);
    if (action.trim().isEmpty) throw ArgumentError('AcciÃ³n requerida.');
    return _datasource
        .getByAction(organizationId, action)
        .take(limit)
        .toList(growable: false);
  }

  void _requireTenant(String organizationId) {
    if (organizationId.trim().isEmpty) {
      throw ArgumentError('organizationId requerido.');
    }
  }
}
