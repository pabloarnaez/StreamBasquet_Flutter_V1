import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/app/app.dart';
import 'package:stream_basquet/core/router/app_routes.dart';
import 'package:stream_basquet/core/router/app_router.dart';
import 'package:stream_basquet/core/router/router_container.dart';
import 'package:stream_basquet/features/authentication/application/controllers/auth_controller.dart';
import 'package:stream_basquet/features/authentication/application/providers/auth_providers.dart';
import 'package:stream_basquet/features/authentication/data/datasources/memory/memory_auth_datasource.dart';
import 'package:stream_basquet/features/authentication/domain/entities/auth_user.dart';
import 'package:stream_basquet/features/authentication/domain/enums/auth_failure_type.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/organizations/data/mocks/mock_tenant_memberships.dart';

/// Test de regresión del bootstrap (SB-025.2A): al restaurar sesión en el
/// splash, la app debe navegar a una ruta autorizada y nunca quedar atascada
/// en `/`.
void main() {
  MemorySeedUser seed(String id, String email) => MemorySeedUser(
    user: AuthUser(
      id: id,
      email: email,
      isEmailVerified: true,
      isActive: true,
      createdAt: DateTime(2026, 1, 1),
    ),
    password: 'secret',
  );

  const adminEmail = 'admin@example.com';
  const noOrgEmail = 'noorg@example.com';

  late MemoryAuthDatasource datasource;

  (ProviderContainer, GoRouter) setUpApp(WidgetTester tester) {
    final previous = routerContainer;
    final container = ProviderContainer(
      overrides: [authDataSourceProvider.overrideWithValue(datasource)],
    );
    routerContainer = container;
    addTearDown(() {
      routerContainer = previous;
      container.dispose();
    });
    return (container, appRouter);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('sesión ausente navega a login', (tester) async {
    datasource = MemoryAuthDatasource();
    final (_, router) = setUpApp(tester);
    router.go(AppRoutes.splash);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: routerContainer,
        child: const StreamBasquetApp(),
      ),
    );
    await settle(tester);

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.login,
    );
  });

  testWidgets('sesión válida restaura, resuelve tenant y navega a inicio', (
    tester,
  ) async {
    datasource = MemoryAuthDatasource(
      now: () => DateTime(2026, 2, 1, 12),
      seedUsers: [seed(MockTenantUsers.organizationAdmin, adminEmail)],
    );
    await datasource.signIn(email: adminEmail, password: 'secret');
    final (container, router) = setUpApp(tester);
    router.go(AppRoutes.splash);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: routerContainer,
        child: const StreamBasquetApp(),
      ),
    );
    await settle(tester);

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.inicio,
    );
    expect(
      container.read(activeOrganizationControllerProvider).activeOrganizationId,
      'org-a',
      reason: 'el tenant debe resolverse desde las membresías restauradas',
    );
  });

  testWidgets('sesión expirada navega a sessionExpired', (tester) async {
    var clock = DateTime(2026, 2, 1, 12);
    datasource = MemoryAuthDatasource(
      now: () => clock,
      seedUsers: [seed(MockTenantUsers.organizationAdmin, adminEmail)],
    );
    await datasource.signIn(email: adminEmail, password: 'secret');
    clock = DateTime(2026, 2, 1, 15);
    final (_, router) = setUpApp(tester);
    router.go(AppRoutes.splash);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: routerContainer,
        child: const StreamBasquetApp(),
      ),
    );
    await settle(tester);

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.sessionExpired,
    );
  });

  testWidgets('memberships vacías redirigen a organizationAccessRequired', (
    tester,
  ) async {
    datasource = MemoryAuthDatasource(
      now: () => DateTime(2026, 2, 1, 12),
      seedUsers: [seed(MockTenantUsers.noOrg, noOrgEmail)],
    );
    await datasource.signIn(email: noOrgEmail, password: 'secret');
    final (_, router) = setUpApp(tester);
    router.go(AppRoutes.splash);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: routerContainer,
        child: const StreamBasquetApp(),
      ),
    );
    await settle(tester);

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.organizationAccessRequired,
    );
  });

  testWidgets('error de restauración navega a login sin quedarse en splash', (
    tester,
  ) async {
    datasource = MemoryAuthDatasource(
      now: () => DateTime(2026, 2, 1, 12),
      seedUsers: [seed(MockTenantUsers.organizationAdmin, adminEmail)],
    );
    datasource.injectFailure(AuthFailureType.sessionUnavailable);
    final (_, router) = setUpApp(tester);
    router.go(AppRoutes.splash);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: routerContainer,
        child: const StreamBasquetApp(),
      ),
    );
    await settle(tester);

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.login,
    );
  });

  testWidgets('cambio de usuario limpia el tenant previo', (tester) async {
    datasource = MemoryAuthDatasource(
      now: () => DateTime(2026, 2, 1, 12),
      seedUsers: [
        seed(MockTenantUsers.organizationAdmin, adminEmail),
        seed(MockTenantUsers.noOrg, noOrgEmail),
      ],
    );
    await datasource.signIn(email: adminEmail, password: 'secret');
    final (container, router) = setUpApp(tester);
    router.go(AppRoutes.splash);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: routerContainer,
        child: const StreamBasquetApp(),
      ),
    );
    await settle(tester);

    expect(
      container.read(activeOrganizationControllerProvider).activeOrganizationId,
      'org-a',
    );

    final signedIn = await container
        .read(authControllerProvider.notifier)
        .signIn(email: noOrgEmail, password: 'secret');
    expect(signedIn, isTrue);
    await settle(tester);

    expect(
      container.read(activeOrganizationControllerProvider).activeOrganizationId,
      isNull,
      reason: 'el cambio de usuario debe limpiar el tenant anterior',
    );
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.organizationAccessRequired,
    );
  });
}
