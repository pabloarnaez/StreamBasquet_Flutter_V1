import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_client.dart';
import '../../../../core/supabase/supabase_remote_store.dart';
import '../../../organizations/data/mocks/mock_tenant_memberships.dart';
import '../../../organizations/domain/enums/organization_module.dart';
import '../../data/datasources/memory/memory_membership_datasource.dart';
import '../../data/datasources/memory/memory_permission_datasource.dart';
import '../../data/datasources/memory/memory_role_datasource.dart';
import '../../data/repositories/membership_repository_impl.dart';
import '../../data/repositories/permission_repository_impl.dart';
import '../../data/repositories/role_repository_impl.dart';
import '../../data/repositories/supabase_membership_repository.dart';
import '../../domain/catalog/authorization_matrix.dart';
import '../../domain/catalog/role_catalog.dart';
import '../../domain/repositories/membership_repository.dart';
import '../../domain/repositories/permission_repository.dart';
import '../../domain/repositories/role_repository.dart';
import '../../domain/services/authorization_service.dart';
import '../controllers/active_organization_controller.dart';
import '../controllers/active_organization_state.dart';

final memoryMembershipDatasourceProvider = Provider<MemoryMembershipDatasource>(
  (ref) => MemoryMembershipDatasource()..seed(mockTenantMemberships),
);

final memoryRoleDatasourceProvider = Provider<MemoryRoleDatasource>(
  (ref) => MemoryRoleDatasource(seedRoles: RoleCatalog.all),
);

final memoryPermissionDatasourceProvider = Provider<MemoryPermissionDatasource>(
  (ref) => MemoryPermissionDatasource(),
);

final membershipRepositoryProvider = Provider<MembershipRepository>((ref) {
  if (SupabaseClientProvider.isAvailable) {
    return SupabaseMembershipRepository(SupabaseRemoteStore.instance);
  }
  return MembershipRepositoryImpl(
    ref.watch(memoryMembershipDatasourceProvider),
  );
});

final roleRepositoryProvider = Provider<RoleRepository>(
  (ref) => RoleRepositoryImpl(ref.watch(memoryRoleDatasourceProvider)),
);

final permissionRepositoryProvider = Provider<PermissionRepository>(
  (ref) =>
      PermissionRepositoryImpl(ref.watch(memoryPermissionDatasourceProvider)),
);

/// Matriz de autorización del sistema.
final authorizationMatrixProvider = Provider<AuthorizationMatrix>(
  (ref) => AuthorizationMatrix.system,
);

/// Servicio de autorización con deny-by-default.
final authorizationServiceProvider = Provider<AuthorizationService>(
  (ref) => AuthorizationService(matrix: ref.watch(authorizationMatrixProvider)),
);

/// Contexto de organización activa del usuario.
final activeOrganizationControllerProvider =
    NotifierProvider<ActiveOrganizationController, ActiveOrganizationState>(
      ActiveOrganizationController.new,
    );

/// Permisos efectivos del usuario en la organización activa (deduplicados).
final activePermissionsProvider = Provider<Set<String>>((ref) {
  final orgState = ref.watch(activeOrganizationControllerProvider);
  final matrix = ref.watch(authorizationMatrixProvider);
  final roleCodes = orgState.roles.map((r) => r.code);
  return matrix.permissionsForRoles(roleCodes);
});

/// Organización activa resuelta (tenant).
final activeOrganizationProvider = Provider((ref) {
  return ref.watch(activeOrganizationControllerProvider).activeOrganization;
});

/// Identificador del tenant activo. Es `null` hasta que el contexto fue
/// resuelto; los repositorios de negocio deben denegar consultas en ese caso.
final activeOrganizationIdProvider = Provider<String?>((ref) {
  return ref.watch(activeOrganizationControllerProvider).activeOrganizationId;
});

/// Configuración de la organización activa.
final activeOrganizationSettingsProvider = Provider((ref) {
  return ref
      .watch(activeOrganizationControllerProvider)
      .activeOrganizationSettings;
});

/// Módulos habilitados en la organización activa (multi-tenant).
final activeModulesProvider = Provider((ref) {
  return ref
      .watch(activeOrganizationControllerProvider)
      .activeOrganizationSettings
      ?.modules;
});

/// Estado de acceso al contexto multi-tenant.
final organizationAccessStatusProvider = Provider((ref) {
  return ref.watch(activeOrganizationControllerProvider).accessStatus;
});

void requireActiveModule(Ref ref, OrganizationModule module) {
  final settings = ref.watch(activeOrganizationSettingsProvider);
  if (settings == null || !settings.isModuleEnabled(module)) {
    throw StateError('MÃ³dulo ${module.code} deshabilitado para el tenant.');
  }
}
