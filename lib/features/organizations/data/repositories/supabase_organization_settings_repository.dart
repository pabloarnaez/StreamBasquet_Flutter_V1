import '../../domain/entities/organization_settings.dart';
import '../../domain/repositories/organization_settings_repository.dart';
import '../datasources/supabase/supabase_organization_datasource.dart';

/// Repositorio de settings por tenant sobre Supabase.
///
/// Una única fila por organización (canónica): la tabla mantiene la columna
/// legacy key/value solo por compatibilidad; el modelo de la app usa las
/// columnas tenant agregadas en V3/V7.
class SupabaseOrganizationSettingsRepository
    implements OrganizationSettingsRepository {
  SupabaseOrganizationSettingsRepository(this._datasource);

  final SupabaseOrganizationDatasource _datasource;

  @override
  Future<OrganizationSettings?> getByOrganization(String organizationId) {
    return _datasource.getSettings(organizationId);
  }

  @override
  Future<OrganizationSettings> save(
    String organizationId,
    OrganizationSettings settings,
  ) {
    return _datasource.saveSettings(settings);
  }
}
