import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authorization/domain/catalog/authorization_matrix.dart';
import 'package:stream_basquet/features/authorization/domain/catalog/permission_catalog.dart';
import 'package:stream_basquet/features/authorization/domain/catalog/role_catalog.dart';
import 'package:stream_basquet/features/authorization/domain/enums/membership_status.dart';
import 'package:stream_basquet/features/authorization/domain/services/authorization_service.dart';

void main() {
  group('PermissionCatalog', () {
    test('define un catálogo no vacío con códigos únicos', () {
      expect(PermissionCatalog.all, isNotEmpty);
      final codes = PermissionCatalog.all.map((p) => p.code).toList();
      expect(codes.toSet().length, codes.length);
      expect(PermissionCatalog.allCodes.length, PermissionCatalog.all.length);
    });

    test('cada código de catálogo existe como constante', () {
      for (final permission in PermissionCatalog.all) {
        expect(
          PermissionCatalog.byCode(permission.code),
          isNotNull,
          reason: 'Falta constante para ${permission.code}',
        );
      }
    });

    test('byCode devuelve null para códigos desconocidos', () {
      expect(PermissionCatalog.byCode('nonexistent'), isNull);
      expect(PermissionCatalog.isValid('nonexistent'), isFalse);
      expect(PermissionCatalog.isValid('club.read'), isTrue);
    });
  });

  group('RoleCatalog', () {
    test('define los 8 roles de sistema con códigos únicos', () {
      expect(RoleCatalog.all.length, 8);
      final codes = RoleCatalog.all.map((r) => r.code).toList();
      expect(codes.toSet().length, codes.length);
    });

    test('super_admin es el único con acceso total', () {
      expect(SystemRoleCode.superAdmin, 'super_admin');
      expect(RoleCatalog.superAdmin.isSystem, isTrue);
    });

    test('byCode resuelve roles de sistema', () {
      expect(RoleCatalog.byCode('club_admin')?.name, 'Administrador de Club');
      expect(RoleCatalog.byCode('nope'), isNull);
      expect(RoleCatalog.isSystemRole('viewer'), isTrue);
    });
  });

  group('AuthorizationMatrix', () {
    test('super_admin recibe todos los permisos del catálogo', () {
      final matrix = AuthorizationMatrix.system;
      final granted = matrix.permissionsFor(SystemRoleCode.superAdmin);
      expect(granted.containsAll(PermissionCatalog.allCodes), isTrue);
    });

    test('viewer recibe permisos de solo lectura', () {
      final matrix = AuthorizationMatrix.system;
      final granted = matrix.permissionsFor(SystemRoleCode.viewer);
      expect(granted.contains(PermissionCatalog.matchRead), isTrue);
      expect(granted.contains(PermissionCatalog.matchCreate), isFalse);
      expect(granted.contains(PermissionCatalog.playerUpdate), isFalse);
    });

    test('roleHas respeta deny-by-default', () {
      final matrix = AuthorizationMatrix.system;
      expect(
        matrix.roleHas(SystemRoleCode.viewer, PermissionCatalog.matchRead),
        isTrue,
      );
      expect(
        matrix.roleHas(SystemRoleCode.viewer, PermissionCatalog.matchCreate),
        isFalse,
      );
      expect(
        matrix.roleHas('unknown_role', PermissionCatalog.matchRead),
        isFalse,
      );
    });

    test('permissionsForRoles deduplica permisos de varios roles', () {
      final matrix = AuthorizationMatrix.system;
      final granted = matrix.permissionsForRoles([
        SystemRoleCode.viewer,
        SystemRoleCode.coach,
        SystemRoleCode.viewer,
      ]);
      expect(
        granted.containsAll({
          PermissionCatalog.matchRead,
          PermissionCatalog.rosterManage,
        }),
        isTrue,
      );
    });
  });

  group('AuthorizationService', () {
    late AuthorizationService service;

    setUp(() {
      service = AuthorizationService(matrix: AuthorizationMatrix.system);
    });

    test('niega por defecto permisos no otorgados', () {
      expect(
        service.can(
          roleCodes: const [SystemRoleCode.viewer],
          permissionCode: PermissionCatalog.matchCreate,
        ),
        isFalse,
      );
    });

    test('permite permisos otorgados al rol', () {
      expect(
        service.can(
          roleCodes: const [SystemRoleCode.viewer],
          permissionCode: PermissionCatalog.matchRead,
        ),
        isTrue,
      );
    });

    test('niega a usuarios inactivos aunque tengan permiso', () {
      expect(
        service.can(
          roleCodes: const [SystemRoleCode.clubAdmin],
          permissionCode: PermissionCatalog.clubUpdate,
          context: const AuthorizationContext(isUserActive: false),
        ),
        isFalse,
      );
    });

    test('niega cuando la membresía no está activa', () {
      expect(
        service.can(
          roleCodes: const [SystemRoleCode.clubAdmin],
          permissionCode: PermissionCatalog.clubUpdate,
          context: const AuthorizationContext(
            membershipStatus: MembershipStatus.invited,
          ),
        ),
        isFalse,
      );
    });

    test('niega cuando la organización del recurso difiere de la activa', () {
      expect(
        service.can(
          roleCodes: const [SystemRoleCode.clubAdmin],
          permissionCode: PermissionCatalog.clubUpdate,
          context: const AuthorizationContext(
            organizationId: 'org-1',
            activeOrganizationId: 'org-2',
          ),
        ),
        isFalse,
      );
    });

    test('permite cuando las organizaciones coinciden', () {
      expect(
        service.can(
          roleCodes: const [SystemRoleCode.clubAdmin],
          permissionCode: PermissionCatalog.clubUpdate,
          context: const AuthorizationContext(
            organizationId: 'org-1',
            activeOrganizationId: 'org-1',
          ),
        ),
        isTrue,
      );
    });

    test('hasAnyRole detecta intersección', () {
      expect(
        service.hasAnyRole(
          roleCodes: const ['coach', 'viewer'],
          expectedRoles: const ['table_official'],
        ),
        isFalse,
      );
      expect(
        service.hasAnyRole(
          roleCodes: const ['coach', 'viewer'],
          expectedRoles: const ['viewer'],
        ),
        isTrue,
      );
    });

    test('isSuperAdmin detecta el bypass de acceso total', () {
      expect(service.isSuperAdmin(const ['super_admin']), isTrue);
      expect(service.isSuperAdmin(const ['viewer']), isFalse);
    });
  });
}
