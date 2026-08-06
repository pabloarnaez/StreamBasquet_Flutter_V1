import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/core/router/app_router.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/control_table/application/providers/control_table_providers.dart';
import 'package:stream_basquet/features/control_table/data/datasources/control_table_memory_data_source.dart';
import 'package:stream_basquet/features/control_table/data/repositories/control_table_repository_impl.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/live_match_events/application/providers/live_match_providers.dart';
import 'package:stream_basquet/features/live_match_events/data/datasources/live_match_memory_data_source.dart';
import 'package:stream_basquet/features/live_match_events/data/repositories/live_match_repository_impl.dart';
import 'package:stream_basquet/features/live_match_events/presentation/pages/live_match_page.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';

import '../live_match_test_helper.dart';

void main() {
  for (final viewport in const [
    (name: 'tablet', size: Size(800, 1000)),
    (name: 'desktop', size: Size(1440, 1000)),
  ]) {
    testWidgets('${viewport.name} muestra marcador y feed sin overflow', (
      tester,
    ) async {
      tester.view.physicalSize = viewport.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final control = ControlTableRepositoryImpl(
        ControlTableMemoryDataSource(),
      );
      await control.createOrGet('org-test', liveSession());
      appRouter.go('/partidos/match/en-vivo');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeOrganizationIdProvider.overrideWithValue('org-test'),
            activeOrganizationSettingsProvider.overrideWithValue(
              OrganizationSettings(
                organizationId: 'org-test',
                modules: const {OrganizationModule.liveStreaming},
              ),
            ),
            controlTableRepositoryProvider.overrideWithValue(control),
            liveMatchRepositoryProvider.overrideWithValue(
              LiveMatchRepositoryImpl(LiveMatchMemoryDataSource()),
            ),
          ],
          child: MaterialApp.router(routerConfig: appRouter),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Marcador público'), findsOneWidget);
      expect(find.text('Últimos eventos'), findsOneWidget);
      expect(find.byKey(const ValueKey('live-clock')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('ruta válida abre vista pública readonly a 320 sin overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final control = ControlTableRepositoryImpl(ControlTableMemoryDataSource());
    await control.createOrGet('org-test', liveSession());
    appRouter.go('/partidos/match/en-vivo');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOrganizationIdProvider.overrideWithValue('org-test'),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(
              organizationId: 'org-test',
              modules: const {OrganizationModule.liveStreaming},
            ),
          ),
          controlTableRepositoryProvider.overrideWithValue(control),
          liveMatchRepositoryProvider.overrideWithValue(
            LiveMatchRepositoryImpl(LiveMatchMemoryDataSource()),
          ),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiveMatchPage), findsOneWidget);
    expect(find.text('Halcones'), findsOneWidget);
    expect(find.text('Leones'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Sumar'), findsNothing);
    expect(find.textContaining('Deshacer'), findsNothing);
    expect(find.textContaining('Finalizar partido'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('ruta inválida muestra error y no crea datos públicos', (
    tester,
  ) async {
    final live = LiveMatchRepositoryImpl(LiveMatchMemoryDataSource());
    appRouter.go('/partidos/missing/en-vivo');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOrganizationIdProvider.overrideWithValue('org-test'),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(
              organizationId: 'org-test',
              modules: const {OrganizationModule.liveStreaming},
            ),
          ),
          controlTableRepositoryProvider.overrideWithValue(
            ControlTableRepositoryImpl(ControlTableMemoryDataSource()),
          ),
          liveMatchRepositoryProvider.overrideWithValue(live),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiveMatchPage), findsOneWidget);
    expect(find.text('No se pudo abrir el partido'), findsOneWidget);
    expect(await live.getSnapshot('org-test', 'missing'), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('320 con nombres largos no desborda', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final control = ControlTableRepositoryImpl(ControlTableMemoryDataSource());
    await control.createOrGet(
      'org-test',
      liveSession(
        homeName: 'Asociación Deportiva Halcones del Norte S.A.',
        awayName: 'Club Social y Deportivo Leones del Este',
      ),
    );
    appRouter.go('/partidos/match/en-vivo');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOrganizationIdProvider.overrideWithValue('org-test'),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(
              organizationId: 'org-test',
              modules: const {OrganizationModule.liveStreaming},
            ),
          ),
          controlTableRepositoryProvider.overrideWithValue(control),
          liveMatchRepositoryProvider.overrideWithValue(
            LiveMatchRepositoryImpl(LiveMatchMemoryDataSource()),
          ),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Marcador público'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('320 con text scale elevado no desborda', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(320, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final control = ControlTableRepositoryImpl(ControlTableMemoryDataSource());
    await control.createOrGet('org-test', liveSession());
    appRouter.go('/partidos/match/en-vivo');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOrganizationIdProvider.overrideWithValue('org-test'),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(
              organizationId: 'org-test',
              modules: const {OrganizationModule.liveStreaming},
            ),
          ),
          controlTableRepositoryProvider.overrideWithValue(control),
          liveMatchRepositoryProvider.overrideWithValue(
            LiveMatchRepositoryImpl(LiveMatchMemoryDataSource()),
          ),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiveMatchPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('estado finished muestra badge finalizado sin desborde', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final control = ControlTableRepositoryImpl(ControlTableMemoryDataSource());
    await control.createOrGet(
      'org-test',
      liveSession(status: ControlTableStatus.finished),
    );
    appRouter.go('/partidos/match/en-vivo');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOrganizationIdProvider.overrideWithValue('org-test'),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(
              organizationId: 'org-test',
              modules: const {OrganizationModule.liveStreaming},
            ),
          ),
          controlTableRepositoryProvider.overrideWithValue(control),
          liveMatchRepositoryProvider.overrideWithValue(
            LiveMatchRepositoryImpl(LiveMatchMemoryDataSource()),
          ),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Finalizado'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
