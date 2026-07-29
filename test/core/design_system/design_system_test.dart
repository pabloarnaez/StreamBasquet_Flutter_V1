import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/core/design_system/design_system.dart';

void main() {
  test('breakpoints classify supported widths', () {
    expect(SbBreakpoints.isMobile(599), isTrue);
    expect(SbBreakpoints.isTablet(600), isTrue);
    expect(SbBreakpoints.isDesktop(1024), isTrue);
    expect(SbBreakpoints.isWide(1440), isTrue);
  });

  testWidgets('themes and core components render in light and dark modes', (
    tester,
  ) async {
    for (final theme in [SbTheme.light, SbTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SbResponsiveContainer(
              child: Column(
                children: [
                  SbPrimaryButton(label: 'Guardar', onPressed: () {}),
                  const SbStatusBadge(
                    label: 'Activo',
                    tone: SbStatusTone.success,
                  ),
                  const SbEmptyState(title: 'Sin datos'),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Guardar'), findsOneWidget);
      expect(find.text('Activo'), findsOneWidget);
      expect(find.text('Sin datos'), findsOneWidget);
    }
  });

  testWidgets('catalog renders at mobile, tablet and desktop widths', (
    tester,
  ) async {
    for (final width in [390.0, 800.0, 1440.0]) {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          theme: SbTheme.light,
          home: const DesignSystemCatalogPage(),
        ),
      );
      expect(find.text('DS-001 Foundations'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
