import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/audit_entry.dart';
import '../../../domain/repositories/audit_repository.dart';
import '../../datasources/supabase/supabase_audit_datasource.dart';

class SupabaseAuditRepository implements AuditRepository {
  SupabaseAuditRepository(this._datasource);

  final SupabaseAuditDatasource _datasource;

  @override
  Future<void> record(AuditEntry entry) =>
      _datasource.insert(entry.organizationId, entry);

  @override
  Future<List<AuditEntry>> getByOrganization(
    String organizationId, {
    int limit = 100,
    int offset = 0,
  }) async {
    return _datasource.getAllByOrganization(organizationId);
  }

  @override
  Future<List<AuditEntry>> getByAction(
    String organizationId,
    String action, {
    int limit = 100,
  }) async {
    if (organizationId.trim().isEmpty || action.trim().isEmpty) {
      throw ArgumentError('Tenant y acciÃ³n requeridos.');
    }
    final entries = await _datasource.getByAction(organizationId, action);
    return entries.take(limit).toList(growable: false);
  }
}

final supabaseAuditRepositoryProvider = Provider<AuditRepository>((ref) {
  return SupabaseAuditRepository(SupabaseAuditDatasource());
});

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  return ref.read(supabaseAuditRepositoryProvider);
});
