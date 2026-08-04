import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/organization_repository.dart';
import '../../domain/repositories/organization_settings_repository.dart';
import '../../domain/services/cross_tenant_rules.dart';
import '../../domain/services/slug_validator.dart';
import '../../data/datasources/memory/memory_organization_datasource.dart';
import '../../data/datasources/memory/memory_organization_settings_datasource.dart';
import '../../data/mocks/mock_organizations.dart';
import '../../data/repositories/organization_repository_impl.dart';
import '../../data/repositories/organization_settings_repository_impl.dart';
import '../services/tenant_context_service.dart';

/// Datasource en memoria de organizaciones, sembrado con mocks multi-tenant.
final memoryOrganizationDatasourceProvider =
    Provider<MemoryOrganizationDatasource>((ref) {
      final datasource =
          MemoryOrganizationDatasource()..seed(mockOrganizations);
      return datasource;
    });

/// Datasource en memoria de settings, sembrado con mocks.
final memoryOrganizationSettingsDatasourceProvider =
    Provider<MemoryOrganizationSettingsDatasource>((ref) {
      final datasource =
          MemoryOrganizationSettingsDatasource()
            ..seed(mockOrganizationSettings);
      return datasource;
    });

final organizationRepositoryProvider = Provider<OrganizationRepository>(
  (ref) => OrganizationRepositoryImpl(
    dataSource: ref.watch(memoryOrganizationDatasourceProvider),
  ),
);

final organizationSettingsRepositoryProvider =
    Provider<OrganizationSettingsRepository>(
      (ref) => OrganizationSettingsRepositoryImpl(
        dataSource: ref.watch(memoryOrganizationSettingsDatasourceProvider),
      ),
    );

/// Reglas centrales de aislamiento multi-tenant.
final crossTenantRulesProvider = Provider<CrossTenantRules>(
  (ref) => const CrossTenantRules(),
);

/// Validador de slugs.
final slugValidatorProvider = Provider<SlugValidator>(
  (ref) => const SlugValidator(),
);

/// Servicio de resolución del contexto multi-tenant.
final tenantContextServiceProvider = Provider<TenantContextService>(
  (ref) => TenantContextService(
    organizationRepository: ref.watch(organizationRepositoryProvider),
    settingsRepository: ref.watch(organizationSettingsRepositoryProvider),
    crossTenantRules: ref.watch(crossTenantRulesProvider),
  ),
);
