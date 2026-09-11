import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/app/app.dart';
import 'package:stream_basquet/core/router/router_container.dart';
import 'package:stream_basquet/features/authentication/application/controllers/auth_controller.dart';
import 'package:stream_basquet/features/authentication/application/providers/auth_providers.dart';
import 'package:stream_basquet/features/authentication/application/services/auth_access_auditor.dart';
import 'package:stream_basquet/features/authentication/data/datasources/memory/memory_auth_datasource.dart';
import 'package:stream_basquet/features/authentication/domain/entities/auth_user.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/organizations/data/mocks/mock_tenant_memberships.dart';
import 'package:stream_basquet/features/audit/domain/entities/audit_entry.dart';
import 'package:stream_basquet/features/audit/domain/repositories/audit_repository.dart';

/// Auditor de acceso que registra eventos sin construir entradas de auditoría
/// (evita la validación de organizationId previa a la resolución del tenant).
class _RecordingAuthAccessAuditor extends AuthAccessAuditor {
  _RecordingAuthAccessAuditor() : super(_NullAuditRepository());

  final List<String> actions = [];

  @override
  Future<void> recordSignInSuccess({
    required String userId,
    String? organizationId,
  }) async {
    actions.add('sign_in_success');
  }

  @override
  Future<void> recordSignInFailed({
    String? userId,
    String? organizationId,
    required String reason,
  }) async {
    actions.add('sign_in_failed');
  }

  @override
  Future<void> recordSignOut({required String userId, String? organizationId}) {
    actions.add('sign_out');
    return Future.value();
  }

  @override
  Future<void> recordSessionRestored({
    required String userId,
    String? organizationId,
  }) async {
    actions.add('session_restored');
  }
}

class _NullAuditRepository implements AuditRepository {
  @override
  Future<void> record(AuditEntry entry) => Future.value();

  @override
  Future<List<AuditEntry>> getByOrganization(
    String organizationId, {
    int limit = 100,
    int offset = 0,
  }) async => const [];

  @override
  Future<List<AuditEntry>> getByAction(
    String organizationId,
    String action, {
    int limit = 100,
  }) async => const [];
}

void main() {
  /// Test el wiring de cierre: al desautenticar, la app debe limpiar el
  /// contexto de organizaciÃ³n activa para no filtrar datos del tenant.
  testWidgets('logout limpia el contexto de organizaciÃ³n activa', (
    tester,
  ) async {
    final previousContainer = routerContainer;
    final auditor = _RecordingAuthAccessAuditor();
    final container = ProviderContainer(
      overrides: [
        authDataSourceProvider.overrideWithValue(
          MemoryAuthDatasource(
            now: () => DateTime(2026, 2, 1, 12),
            seedUsers: [
              MemorySeedUser(
                user: AuthUser(
                  id: MockTenantUsers.organizationAdmin,
                  email: 'admin@example.com',
                  isEmailVerified: true,
                  isActive: true,
                  createdAt: DateTime(2026, 1, 1),
                ),
                password: 'secret',
              ),
            ],
          ),
        ),
        authAccessAuditorProvider.overrideWithValue(auditor),
      ],
    );
    routerContainer = container;

    addTearDown(() {
      routerContainer = previousContainer;
      container.dispose();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const StreamBasquetApp(),
      ),
    );
    await tester.pump();

    final authController = container.read(authControllerProvider.notifier);
    final signedIn = await authController.signIn(
      email: 'admin@example.com',
      password: 'secret',
    );
    expect(signedIn, isTrue);
    await tester.pump();

    final orgController = container.read(
      activeOrganizationControllerProvider.notifier,
    );
    await orgController.loadMemberships(MockTenantUsers.organizationAdmin);
    await tester.pump();
    await tester.pump();

    expect(
      container.read(activeOrganizationControllerProvider).activeOrganizationId,
      'org-a',
      reason: 'El contexto multi-tenant debe resolverse antes del logout',
    );

    await authController.signOut();
    await tester.pump();

    expect(
      container.read(activeOrganizationControllerProvider).activeOrganizationId,
      isNull,
      reason: 'El logout debe limpiar el tenant activo',
    );
    expect(container.read(authControllerProvider).user, isNull);
  });
}
