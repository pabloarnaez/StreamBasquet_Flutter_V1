import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/core/router/app_router.dart';
import 'package:stream_basquet/features/control_table/application/providers/control_table_providers.dart';
import 'package:stream_basquet/features/control_table/data/datasources/control_table_memory_data_source.dart';
import 'package:stream_basquet/features/control_table/data/repositories/control_table_repository_impl.dart';
import 'package:stream_basquet/features/live_match_events/application/providers/live_match_providers.dart';
import 'package:stream_basquet/features/live_match_events/data/datasources/live_match_memory_data_source.dart';
import 'package:stream_basquet/features/live_match_events/data/repositories/live_match_repository_impl.dart';
import 'package:stream_basquet/features/live_match_events/presentation/pages/live_match_page.dart';

import '../live_match_test_helper.dart';

void main() {
  testWidgets('ruta válida abre vista pública readonly a 320 sin overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final control = ControlTableRepositoryImpl(ControlTableMemoryDataSource());
    await control.createOrGet(liveSession());
    appRouter.go('/partidos/match/en-vivo');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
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
    expect(await live.getSnapshot('missing'), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
