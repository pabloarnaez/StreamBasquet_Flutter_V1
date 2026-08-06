import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/audit_entry.dart';

class SupabaseAuditDatasource extends SupabaseDatasourceHelper<AuditEntry> {
  SupabaseAuditDatasource() : super('audit_logs');

  Future<List<AuditEntry>> getByAction(String organizationId, String action) =>
      query(organizationId: organizationId, column: 'action', value: action);
}
