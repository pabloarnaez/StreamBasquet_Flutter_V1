import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/organizations/data/datasources/memory/memory_organization_datasource.dart';
import 'package:stream_basquet/features/organizations/data/datasources/memory/memory_organization_settings_datasource.dart';
import 'package:stream_basquet/features/organizations/data/mocks/mock_organizations.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization.dart';

void main() {
  group('MemoryOrganizationDatasource', () {
    late MemoryOrganizationDatasource datasource;

    setUp(() {
      datasource = MemoryOrganizationDatasource()..seed(mockOrganizations);
    });

    test('seed carga organizaciones mock', () {
      expect(datasource.getAll().length, mockOrganizations.length);
    });

    test('getById recupera por id', () {
      final org = datasource.getById('org-a');
      expect(org, isNotNull);
      expect(org!.slug, 'asociacion-capital');
    });

    test('getBySlug es case-insensitive', () {
      expect(datasource.getBySlug('ASOCIACION-CAPITAL')?.id, 'org-a');
      expect(datasource.getBySlug('inexistente'), isNull);
    });

    test('save actualiza y crea con copias defensivas', () {
      datasource.save(
        const Organization(id: 'org-new', name: 'Nueva', slug: 'nueva-org'),
      );
      expect(datasource.getById('org-new'), isNotNull);
      expect(datasource.getAll().length, mockOrganizations.length + 1);
    });

    test('clear vacía el datasource', () {
      datasource.clear();
      expect(datasource.getAll(), isEmpty);
    });
  });

  group('MemoryOrganizationSettingsDatasource', () {
    late MemoryOrganizationSettingsDatasource datasource;

    setUp(() {
      datasource =
          MemoryOrganizationSettingsDatasource()
            ..seed(mockOrganizationSettings);
    });

    test('getByOrganization devuelve settings del tenant', () {
      final settings = datasource.getByOrganization('org-a');
      expect(settings, isNotNull);
      expect(settings!.shortName, 'ABC');
    });

    test('save actualiza settings del tenant', () {
      final updated = datasource
          .getByOrganization('org-a')!
          .copyWith(shortName: 'CAP');
      datasource.save(updated.organizationId, updated);
      expect(datasource.getByOrganization('org-a')!.shortName, 'CAP');
    });

    test('devuelve null para organización sin settings', () {
      expect(datasource.getByOrganization('org-inexistente'), isNull);
    });
  });
}
