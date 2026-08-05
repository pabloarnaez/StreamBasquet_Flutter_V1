import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/router/app_routes.dart';
import 'package:stream_basquet/core/router/auth_redirect.dart';
import 'package:stream_basquet/features/authentication/application/controllers/auth_state.dart';
import 'package:stream_basquet/features/authentication/domain/enums/auth_status.dart';
import 'package:stream_basquet/features/authorization/application/controllers/active_organization_state.dart';
import 'package:stream_basquet/features/authorization/domain/catalog/role_catalog.dart';
import 'package:stream_basquet/features/authorization/domain/entities/role.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_access_status.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_status.dart';

void main() {
  const unauthenticated = AuthState(status: AuthStatus.unauthenticated);
  const unknown = AuthState(status: AuthStatus.unknown);
  const authenticated = AuthState(status: AuthStatus.authenticated);
  const error = AuthState(status: AuthStatus.error);
  const noOrg = ActiveOrganizationState();

  ActiveOrganizationState orgWithRoles(List<String> roleCodes) {
    final roles = <Role>[];
    for (final code in roleCodes) {
      final role = RoleCatalog.byCode(code);
      if (role != null) roles.add(role);
    }
    return ActiveOrganizationState(
      memberships: const [],
      activeOrganizationId: 'org-1',
      activeOrganization: const Organization(
        id: 'org-1',
        name: 'OrganizaciÃ³n',
        slug: 'organizacion',
      ),
      activeOrganizationSettings: OrganizationSettings(organizationId: 'org-1'),
      roles: roles,
    );
  }

  group('resolveAuthRedirect', () {
    test('deja pasar rutas públicas sin autenticación', () {
      expect(
        resolveAuthRedirect(
          authState: unauthenticated,
          orgState: noOrg,
          path: AppRoutes.login,
        ),
        isNull,
      );
      expect(
        resolveAuthRedirect(
          authState: unknown,
          orgState: noOrg,
          path: AppRoutes.splash,
        ),
        isNull,
      );
      expect(
        resolveAuthRedirect(
          authState: unauthenticated,
          orgState: noOrg,
          path: AppRoutes.forbidden,
        ),
        isNull,
      );
    });

    test('deja pasar durante estados transitorios', () {
      for (final status in [
        AuthStatus.unknown,
        AuthStatus.authenticating,
        AuthStatus.refreshing,
        AuthStatus.signingOut,
      ]) {
        expect(
          resolveAuthRedirect(
            authState: AuthState(status: status),
            orgState: noOrg,
            path: AppRoutes.inicio,
          ),
          isNull,
          reason: 'status $status no debería redirigir',
        );
      }
    });

    test('redirige a login cuando no hay autenticación', () {
      expect(
        resolveAuthRedirect(
          authState: unauthenticated,
          orgState: noOrg,
          path: AppRoutes.inicio,
        ),
        AppRoutes.login,
      );
      expect(
        resolveAuthRedirect(
          authState: error,
          orgState: noOrg,
          path: AppRoutes.clubes,
        ),
        AppRoutes.login,
      );
      expect(
        resolveAuthRedirect(
          authState: unauthenticated,
          orgState: noOrg,
          path: AppRoutes.dashboard,
        ),
        AppRoutes.login,
      );
    });

    test('requiere organización para rutas protegidas', () {
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: noOrg,
          path: AppRoutes.inicio,
        ),
        AppRoutes.organizationAccessRequired,
      );
    });

    test('super_admin no necesita organización ni permisos', () {
      final superAdmin = orgWithRoles([SystemRoleCode.superAdmin]);
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: superAdmin,
          path: AppRoutes.inicio,
        ),
        isNull,
      );
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: superAdmin,
          path: '${AppRoutes.clubes}/new',
        ),
        isNull,
      );
    });

    test('niega permisos no otorgados con forbidden', () {
      final viewer = orgWithRoles([SystemRoleCode.viewer]);
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: viewer,
          path: '${AppRoutes.clubes}/new',
        ),
        AppRoutes.forbidden,
      );
    });

    test('permite rutas cuando el rol tiene el permiso', () {
      final clubAdmin = orgWithRoles([SystemRoleCode.clubAdmin]);
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: clubAdmin,
          path: '${AppRoutes.clubes}/new',
        ),
        isNull,
      );
    });

    test('ruta de streaming no exige organización pero sí permiso', () {
      final viewer = orgWithRoles([SystemRoleCode.viewer]);
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: viewer,
          path: '/streaming/live-123',
        ),
        AppRoutes.forbidden,
      );
    });
  });

  test('mÃ³dulo deshabilitado deniega ruta aunque exista permiso', () {
    final state = orgWithRoles([SystemRoleCode.clubAdmin]).copyWith(
      activeOrganizationSettings: OrganizationSettings(
        organizationId: 'org-1',
        modules: const {},
      ),
    );
    expect(
      resolveAuthRedirect(
        authState: authenticated,
        orgState: state,
        path: AppRoutes.clubes,
      ),
      AppRoutes.forbidden,
    );
  });

  group('requiresOrganization', () {
    test('identifica rutas protegidas', () {
      expect(requiresOrganization(AppRoutes.inicio), isTrue);
      expect(requiresOrganization(AppRoutes.dashboard), isTrue);
      expect(requiresOrganization('${AppRoutes.clubes}/1'), isTrue);
      expect(requiresOrganization(AppRoutes.login), isFalse);
      expect(requiresOrganization(AppRoutes.splash), isFalse);
    });
  });

  group('redirects multi-tenant (SB-023)', () {
    const archivedOrg = Organization(
      id: 'org-archived',
      name: 'Archivada',
      slug: 'org-archived',
      status: OrganizationStatus.archived,
    );

    test('organización archivada redirige a organizationArchived', () {
      const state = ActiveOrganizationState(
        memberships: [],
        activeOrganizationId: 'org-archived',
        roles: [],
        activeOrganization: archivedOrg,
        accessStatus: OrganizationAccessStatus.organizationArchived,
      );
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: state,
          path: AppRoutes.inicio,
        ),
        AppRoutes.organizationArchived,
      );
    });

    test('acceso denegado redirige a organizationDenied', () {
      const state = ActiveOrganizationState(
        memberships: [],
        activeOrganizationId: 'org-b',
        roles: [],
        accessStatus: OrganizationAccessStatus.accessDenied,
      );
      expect(
        resolveAuthRedirect(
          authState: authenticated,
          orgState: state,
          path: AppRoutes.clubes,
        ),
        AppRoutes.organizationDenied,
      );
    });

    test('rutas de organizaciones no exigen organización activa', () {
      for (final path in [
        AppRoutes.organizations,
        '${AppRoutes.organizations}/new',
        AppRoutes.organizationSettings,
        AppRoutes.organizationArchived,
        AppRoutes.organizationDenied,
      ]) {
        expect(
          resolveAuthRedirect(
            authState: authenticated,
            orgState: noOrg,
            path: path,
          ),
          isNull,
          reason: 'path $path debería pasar sin org activa',
        );
      }
    });

    test(
      'sin org activa y estado activo redirige a organizationAccessRequired',
      () {
        expect(
          resolveAuthRedirect(
            authState: authenticated,
            orgState: noOrg,
            path: AppRoutes.inicio,
          ),
          AppRoutes.organizationAccessRequired,
        );
      },
    );
  });

  group('requiredPermissionFor', () {
    test('mapea rutas a permisos', () {
      expect(requiredPermissionFor('${AppRoutes.clubes}/new'), isNotNull);
      expect(requiredPermissionFor('${AppRoutes.clubes}/1'), isNotNull);
      expect(requiredPermissionFor(AppRoutes.login), isNull);
    });
  });
}
