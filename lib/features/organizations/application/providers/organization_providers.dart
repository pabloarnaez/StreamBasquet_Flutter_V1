import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_client.dart';
import '../../../../core/supabase/supabase_remote_store.dart';
import '../../../audit/data/datasources/memory/memory_audit_datasource.dart';
import '../../../authorization/application/providers/authorization_providers.dart';

import '../../domain/repositories/organization_repository.dart';
import '../../domain/repositories/organization_settings_repository.dart';
import '../../domain/services/cross_tenant_rules.dart';
import '../../domain/services/slug_validator.dart';
import '../../data/datasources/memory/memory_organization_datasource.dart';
import '../../data/datasources/memory/memory_organization_settings_datasource.dart';
import '../../data/datasources/supabase/supabase_organization_datasource.dart';
import '../../data/mocks/mock_organizations.dart';
import '../../data/repositories/organization_repository_impl.dart';
import '../../data/repositories/organization_settings_repository_impl.dart';
import '../../data/repositories/supabase_organization_repository.dart';
import '../../data/repositories/supabase_organization_settings_repository.dart';
import '../services/tenant_context_service.dart';
import '../services/organization_provisioning_service.dart';
import '../services/organization_audit_service.dart';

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

final organizationRepositoryProvider = Provider<OrganizationRepository>((ref) {
  if (SupabaseClientProvider.isAvailable) {
    return SupabaseOrganizationRepository(
      SupabaseOrganizationDatasource(SupabaseRemoteStore.instance),
      client: SupabaseClientProvider.client,
    );
  }
  return OrganizationRepositoryImpl(
    dataSource: ref.watch(memoryOrganizationDatasourceProvider),
  );
});

final organizationSettingsRepositoryProvider =
    Provider<OrganizationSettingsRepository>((ref) {
      if (SupabaseClientProvider.isAvailable) {
        return SupabaseOrganizationSettingsRepository(
          SupabaseOrganizationDatasource(SupabaseRemoteStore.instance),
        );
      }
      return OrganizationSettingsRepositoryImpl(
        dataSource: ref.watch(memoryOrganizationSettingsDatasourceProvider),
      );
    });

/// Reglas centrales de aislamiento multi-tenant.
final crossTenantRulesProvider = Provider<CrossTenantRules>(
  (ref) => const CrossTenantRules(),
);

/// Validador de slugs.
final slugValidatorProvider = Provider<SlugValidator>(
  (ref) => const SlugValidator(),
);

final memoryOrganizationAuditDatasourceProvider =
    Provider<MemoryAuditDatasource>((ref) => MemoryAuditDatasource());

final organizationProvisioningServiceProvider =
    Provider<OrganizationProvisioningService>((ref) {
      return OrganizationProvisioningService(
        organizations: ref.watch(memoryOrganizationDatasourceProvider),
        settings: ref.watch(memoryOrganizationSettingsDatasourceProvider),
        memberships: ref.watch(memoryMembershipDatasourceProvider),
        audit: ref.watch(memoryOrganizationAuditDatasourceProvider),
      );
    });

final organizationAuditServiceProvider = Provider<OrganizationAuditService>(
  (ref) => OrganizationAuditService(
    ref.watch(memoryOrganizationAuditDatasourceProvider),
  ),
);

/// Servicio de resolución del contexto multi-tenant.
final tenantContextServiceProvider = Provider<TenantContextService>(
  (ref) => TenantContextService(
    organizationRepository: ref.watch(organizationRepositoryProvider),
    settingsRepository: ref.watch(organizationSettingsRepositoryProvider),
    crossTenantRules: ref.watch(crossTenantRulesProvider),
  ),
);
