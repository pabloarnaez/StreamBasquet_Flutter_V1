import '../../../../../core/supabase/supabase_client.dart';
import '../../../domain/entities/control_table_models.dart';

class SupabaseControlTableDatasource {
  bool get _available => SupabaseClientProvider.isAvailable;

  Future<ControlTableSession?> getByMatchId(String matchId) async {
    if (!_available) return null;
    return null;
  }

  Future<ControlTableSession> save(ControlTableSession session) async {
    if (!_available) return session;
    return session;
  }
}
