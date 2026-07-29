import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/core/design_system/design_system.dart';
import 'package:stream_basquet/core/router/app_routes.dart';

Widget _app(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? SbTheme.light,
    home: Scaffold(body: child),
  );
}

void main() {
  group('foundations', () {
    test('exposes the semantic tokens required by DS-001', () {
      expect(SbColors.primary, const Color(0xFF0066FF));
      expect(SbColors.secondary, const Color(0xFFFF7A00));
      expect(SbColors.surfaceElevated, isNot(SbColors.surfaceContainer));
      expect(SbColors.textDisabled, isNot(SbColors.textPrimary));
      expect(SbColors.borderStrong, isNot(SbColors.border));
      expect(SbSpacing.xxxl, 64);
      expect(SbRadius.full, greaterThan(SbRadius.extraLarge));
      expect(SbMotion.standard, const Duration(milliseconds: 250));
      expect(SbElevation.medium, 3);
    });

    test('classifies supported breakpoints at their boundaries', () {
      expect(SbBreakpoints.isMobile(599), isTrue);
      expect(SbBreakpoints.isTablet(600), isTrue);
      expect(SbBreakpoints.isDesktop(1024), isTrue);
      expect(SbBreakpoints.isWide(1440), isTrue);
    });
  });

  group('themes', () {
    test('builds a Material 3 light theme from semantic colors', () {
      expect(SbTheme.light.useMaterial3, isTrue);
      expect(SbTheme.light.brightness, Brightness.light);
      expect(SbTheme.light.colorScheme.primary, SbColors.primary);
      expect(
        SbTheme.light.colorScheme.surfaceContainer,
        SbColors.surfaceContainer,
      );
    });

    test('builds a Material 3 dark theme from dark semantic colors', () {
      expect(SbTheme.dark.useMaterial3, isTrue);
      expect(SbTheme.dark.brightness, Brightness.dark);
      expect(SbTheme.dark.colorScheme.surface, SbColors.darkSurface);
      expect(
        SbTheme.dark.colorScheme.surfaceContainer,
        SbColors.darkSurfaceContainer,
      );
    });
  });

  group('components', () {
    testWidgets('primary button is disabled when callback is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const SbPrimaryButton(label: 'Guardar', onPressed: null)),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.text('Guardar'), findsOneWidget);
    });

    testWidgets('primary button disables interaction while loading', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _app(
          SbPrimaryButton(
            label: 'Guardar',
            loading: true,
            onPressed: () => presses++,
          ),
        ),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(presses, 0);
    });

    testWidgets('status badge renders its label and semantic tone', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const SbStatusBadge(
            label: 'Activo',
            tone: SbStatusTone.success,
            icon: Icons.check,
          ),
        ),
      );

      expect(find.text('Activo'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Activo')),
        matchesSemantics(label: 'Estado: Activo'),
      );
    });

    testWidgets('empty state renders message and optional action', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          SbEmptyState(
            title: 'Sin equipos',
            message: 'Creá el primero.',
            actionLabel: 'Crear',
            onAction: () {},
          ),
        ),
      );

      expect(find.text('Sin equipos'), findsOneWidget);
      expect(find.text('Creá el primero.'), findsOneWidget);
      expect(find.text('Crear'), findsOneWidget);
    });

    testWidgets('responsive container changes padding by breakpoint', (
      tester,
    ) async {
      Future<double> paddingAt(double width) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          _app(const SbResponsiveContainer(child: Text('Contenido'))),
        );
        final padding = tester.widget<Padding>(
          find.descendant(
            of: find.byKey(const ValueKey('sb-responsive-content')),
            matching: find.byType(Padding),
          ),
        );
        return (padding.padding as EdgeInsets).left;
      }

      expect(await paddingAt(390), SbSpacing.md);
      expect(await paddingAt(800), SbSpacing.lg);
      expect(await paddingAt(1200), SbSpacing.xl);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });
  });

  testWidgets('catalog renders every required section in both themes', (
    tester,
  ) async {
    for (final theme in [SbTheme.light, SbTheme.dark]) {
      tester.view.physicalSize = const Size(1440, 4000);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(theme: theme, home: const DesignSystemCatalogPage()),
      );

      for (final section in [
        'Paleta',
        'Tipografías',
        'Espaciados y radios',
        'Botones',
        'Formularios',
        'Cards y badges',
        'Estados vacíos, errores y loading',
        'Diálogos',
        'Filtros',
        'Responsive',
      ]) {
        expect(find.text(section), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
    expect(AppRoutes.designSystem, '/internal/design-system');
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
