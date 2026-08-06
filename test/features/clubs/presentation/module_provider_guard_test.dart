import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/clubs/domain/entities/club.dart';
import 'package:stream_basquet/features/clubs/domain/repositories/club_repository.dart';
import 'package:stream_basquet/features/clubs/presentation/providers/club_providers.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';

void main() {
  test(
    'provider no consulta repository con mÃ³dulo clubs deshabilitado',
    () async {
      final repository = _CountingClubRepository();
      final container = ProviderContainer(
        overrides: [
          activeOrganizationIdProvider.overrideWithValue('org-test'),
          activeOrganizationSettingsProvider.overrideWithValue(
            OrganizationSettings(organizationId: 'org-test', modules: const {}),
          ),
          clubRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(clubListProvider.future),
        throwsStateError,
      );
      expect(repository.readCount, 0);
    },
  );
}

class _CountingClubRepository implements ClubRepository {
  int readCount = 0;

  @override
  Future<List<Club>> getAllByOrganization(String organizationId) async {
    readCount++;
    return const [];
  }

  @override
  Future<Club?> getById(String organizationId, String id) async => null;

  @override
  Future<Club> create(String organizationId, Club club) =>
      throw UnimplementedError();

  @override
  Future<Club> update(String organizationId, Club club) =>
      throw UnimplementedError();

  @override
  Future<void> delete(String organizationId, String id) async {}
}
