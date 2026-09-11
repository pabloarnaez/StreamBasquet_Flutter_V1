import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authentication/presentation/pages/configuration_error_page.dart';

void main() {
  testWidgets('muestra el estado de configuración ausente sin acciones', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ConfigurationErrorPage()));

    expect(find.text('Servicio no disponible'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });
}
