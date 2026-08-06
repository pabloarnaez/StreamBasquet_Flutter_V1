import '../../../../../core/supabase/supabase_client.dart';
import '../../../../../core/errors/tenant_exception.dart';
import '../../../domain/entities/control_table_models.dart';

class SupabaseControlTableDatasource {
  bool get _available => SupabaseClientProvider.isAvailable;

  Future<ControlTableSession?> getByMatchId(
    String organizationId,
    String matchId,
  ) async {
    requireOrganizationId(organizationId);
    if (!_available) return null;
    return null;
  }

  Future<ControlTableSession> save(
    String organizationId,
    ControlTableSession session,
  ) async {
    requireOrganizationId(organizationId);
    if (session.organizationId != organizationId) throw const TenantMismatch();
    if (!_available) return session;
    return session;
  }
}
