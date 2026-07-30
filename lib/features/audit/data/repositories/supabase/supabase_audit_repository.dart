import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/audit_entry.dart';
import '../../../domain/repositories/audit_repository.dart';
import '../../datasources/supabase/supabase_audit_datasource.dart';

class SupabaseAuditRepository implements AuditRepository {
  SupabaseAuditRepository(this._datasource);

  final SupabaseAuditDatasource _datasource;

  @override
  Future<void> record(AuditEntry entry) => _datasource.insert(entry);

  @override
  Future<List<AuditEntry>> getByOrganization(
    String organizationId, {
    int limit = 100,
    int offset = 0,
  }) async {
    return _datasource.getAll(organizationId: organizationId);
  }

  @override
  Future<List<AuditEntry>> getByAction(String action, {int limit = 100}) async {
    return _datasource.getByAction(action);
  }
}

final supabaseAuditRepositoryProvider = Provider<AuditRepository>((ref) {
  return SupabaseAuditRepository(SupabaseAuditDatasource());
});

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  return ref.read(supabaseAuditRepositoryProvider);
});
