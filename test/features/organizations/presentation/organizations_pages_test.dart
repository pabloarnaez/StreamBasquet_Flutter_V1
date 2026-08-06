import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/organizations/presentation/pages/organization_archived_page.dart';
import 'package:stream_basquet/features/organizations/presentation/pages/organization_denied_page.dart';
import 'package:stream_basquet/features/organizations/presentation/pages/organizations_page.dart';

void main() {
  testWidgets('página de organizaciones sin contexto muestra estado vacío', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: OrganizationsPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Organizaciones'), findsOneWidget);
    expect(find.textContaining('Todavía no pertenecés'), findsOneWidget);
    expect(find.text('Crear organización'), findsWidgets);
  });

  testWidgets('página archivada informa estado y ofrece elegir otra', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: OrganizationArchivedPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Organización archivada'), findsOneWidget);
    expect(find.text('Elegir organización'), findsOneWidget);
  });

  testWidgets('página denegada informa acceso y ofrece elegir otra', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: OrganizationDeniedPage())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Acceso denegado'), findsOneWidget);
    expect(find.text('Elegir organización'), findsOneWidget);
  });
}
