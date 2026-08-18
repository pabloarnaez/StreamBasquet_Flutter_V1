import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/router/app_error_page.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(home: child);

  group('AppErrorPage', () {
    testWidgets('muestra estado de ruta desconocida sin stack trace', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const AppErrorPage()));
      expect(find.text('Página no encontrada'), findsOneWidget);
      expect(
        find.text('La dirección solicitada no existe o no está disponible.'),
        findsOneWidget,
      );
      expect(find.text('Volver al inicio'), findsOneWidget);
      expect(find.textContaining('Stack'), findsNothing);
      expect(find.textContaining('Exception'), findsNothing);
    });

    testWidgets('muestra estado genérico sin exponer el error interno', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(AppErrorPage(error: StateError('detalle interno'))),
      );
      expect(find.text('Algo salió mal'), findsOneWidget);
      expect(find.textContaining('detalle interno'), findsNothing);
    });

    testWidgets('no produce overflow en viewport de 320px', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(const AppErrorPage()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Página no encontrada'), findsOneWidget);
    });

    testWidgets('no produce overflow con text scale 1.6', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: const AppErrorPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
