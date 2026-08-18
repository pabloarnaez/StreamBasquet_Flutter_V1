import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/dashboard/application/providers/dashboard_providers.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_section_state.dart';
import 'package:stream_basquet/features/dashboard/domain/entities/dashboard_snapshot.dart';
import 'package:stream_basquet/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';

class _FakeRepository implements DashboardRepository {
  int calls = 0;
  bool throwOnNext = false;

  @override
  Future<DashboardSnapshot> getDashboard(DashboardContext context) async {
    calls++;
    if (throwOnNext) {
      throwOnNext = false;
      throw StateError('repo boom');
    }
    return DashboardSnapshot(
      tenantId: context.tenantId,
      generatedAt: DateTime.now(),
      sections: const {},
    );
  }

  @override
  Future<DashboardSnapshot> retrySection(
    DashboardSection section,
    DashboardContext context,
  ) async {
    return getDashboard(context);
  }
}

final _contextState = StateProvider<DashboardContext?>((ref) => null);

DashboardContext context(String tenant) => DashboardContext(
  tenantId: tenant,
  enabledModules: OrganizationModule.values.toSet(),
  permissions: const {},
  roleCodes: const {},
);

void main() {
  late ProviderContainer container;
  late _FakeRepository repo;

  setUp(() {
    repo = _FakeRepository();
    container = ProviderContainer(
      overrides: [
        dashboardContextProvider.overrideWith(
          (ref) => ref.watch(_contextState),
        ),
        dashboardRepositoryProvider.overrideWith((ref) => repo),
      ],
    );
    // Mantiene vivo el AutoDispose provider durante el test.
    container.listen(dashboardControllerProvider, (_, __) {});
  });

  tearDown(() => container.dispose());

  Future<DashboardSnapshot> read() async {
    return container.read(dashboardControllerProvider.future);
  }

  test('build carga el snapshot del tenant activo', () async {
    container.read(_contextState.notifier).state = context('org-a');
    final snapshot = await read();
    expect(snapshot.tenantId, 'org-a');
    expect(repo.calls, 1);
  });

  test('logout (sin tenant) produce snapshot sin tenant activo', () async {
    final snapshot = await read();
    expect(snapshot.hasActiveTenant, isFalse);
    expect(snapshot.tenantId, isNull);
  });

  test('cambio A→B→A invalida y nunca entrega stale', () async {
    container.read(_contextState.notifier).state = context('org-a');
    expect((await read()).tenantId, 'org-a');

    container.read(_contextState.notifier).state = context('org-b');
    expect((await read()).tenantId, 'org-b');

    container.read(_contextState.notifier).state = context('org-a');
    final finalSnapshot = await read();
    expect(finalSnapshot.tenantId, 'org-a');
  });

  test('refresh evita doble llamada concurrente', () async {
    container.read(_contextState.notifier).state = context('org-a');
    await read();
    expect(repo.calls, 1);

    final first =
        container.read(dashboardControllerProvider.notifier).refresh();
    final second =
        container.read(dashboardControllerProvider.notifier).refresh();
    await Future.wait([first, second]);
    // 1 inicial + 1 refresh (el segundo refresh se descarta).
    expect(repo.calls, 2);
  });

  test('error del repositorio queda como AsyncError', () async {
    container.read(_contextState.notifier).state = context('org-a');
    repo.throwOnNext = true;
    await expectLater(read(), throwsStateError);
  });
}
