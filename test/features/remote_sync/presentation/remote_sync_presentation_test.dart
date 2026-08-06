import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/core/router/app_router.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';
import 'package:stream_basquet/features/remote_sync/presentation/pages/remote_sync_diagnostics_page.dart';
import 'package:stream_basquet/features/remote_sync/presentation/widgets/remote_sync_status_panel.dart';

void main() {
  testWidgets('status panel idle es compacto y no expone secretos', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: _tenantOverrides,
        child: const MaterialApp(
          home: Scaffold(body: RemoteSyncStatusPanel(matchId: 'match')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sin inicializar'), findsOneWidget);
    expect(find.textContaining('token'), findsNothing);
    expect(find.textContaining('password'), findsNothing);
  });

  testWidgets(
    'ruta diagnóstico es responsive a 320 y no tiene controles deportivos',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      appRouter.go('/internal/remote-sync/match');
      await tester.pumpWidget(
        ProviderScope(
          overrides: _tenantOverrides,
          child: MaterialApp.router(routerConfig: appRouter),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RemoteSyncDiagnosticsPage), findsOneWidget);
      expect(find.text('Remote Sync Diagnostics'), findsOneWidget);
      expect(find.text('Forzar sync'), findsOneWidget);
      expect(find.textContaining('+1'), findsNothing);
      expect(find.textContaining('Deshacer'), findsNothing);
      expect(find.textContaining('Finalizar partido'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('diagnóstico con ID inválido muestra error controlado', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: RemoteSyncDiagnosticsPage(matchId: '')),
      ),
    );
    expect(find.text('ID de partido inválido'), findsOneWidget);
  });
}

final _tenantOverrides = <Override>[
  activeOrganizationIdProvider.overrideWithValue('org-test'),
  activeOrganizationSettingsProvider.overrideWithValue(
    OrganizationSettings(
      organizationId: 'org-test',
      modules: const {OrganizationModule.liveStreaming},
    ),
  ),
];
