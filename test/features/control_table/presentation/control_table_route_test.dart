import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/core/router/app_router.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/control_table/application/providers/control_table_providers.dart';
import 'package:stream_basquet/features/control_table/data/datasources/control_table_memory_data_source.dart';
import 'package:stream_basquet/features/control_table/data/repositories/control_table_repository_impl.dart';
import 'package:stream_basquet/features/control_table/presentation/pages/control_table_page.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';

void main() {
  testWidgets('ruta de mesa resuelve y un match inválido no crea sesión', (
    tester,
  ) async {
    final repository = ControlTableRepositoryImpl(
      ControlTableMemoryDataSource(),
    );
    appRouter.go('/partidos/missing-match/mesa-control');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOrganizationIdProvider.overrideWithValue('org-test'),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(organizationId: 'org-test'),
          ),
          controlTableRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ControlTablePage), findsOneWidget);
    expect(find.text('No se pudo abrir la mesa'), findsOneWidget);
    expect(await repository.getByMatchId('org-test', 'missing-match'), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
