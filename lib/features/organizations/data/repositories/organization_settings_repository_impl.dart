import '../../domain/entities/organization_settings.dart';
import '../../domain/repositories/organization_settings_repository.dart';
import '../datasources/memory/memory_organization_settings_datasource.dart';

/// Implementación en memoria del repositorio de settings.
class OrganizationSettingsRepositoryImpl
    implements OrganizationSettingsRepository {
  OrganizationSettingsRepositoryImpl({required this.dataSource});

  final MemoryOrganizationSettingsDatasource dataSource;

  @override
  Future<OrganizationSettings?> getByOrganization(String organizationId) async {
    return dataSource.getByOrganization(organizationId);
  }

  @override
  Future<OrganizationSettings> save(
    String organizationId,
    OrganizationSettings settings,
  ) async {
    return dataSource.save(organizationId, settings);
  }
}
