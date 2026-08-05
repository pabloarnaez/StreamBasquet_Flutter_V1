import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/club.dart';
import '../../../domain/repositories/club_repository.dart';
import '../../datasources/supabase/supabase_club_datasource.dart';

class SupabaseClubRepository implements ClubRepository {
  SupabaseClubRepository(this._datasource);

  final SupabaseClubDatasource _datasource;

  @override
  Future<List<Club>> getAllByOrganization(String organizationId) =>
      _datasource.getByOrganization(organizationId);

  @override
  Future<Club?> getById(String organizationId, String id) =>
      _datasource.getByTenantId(organizationId, id);

  @override
  Future<Club> create(String organizationId, Club club) =>
      _datasource.insert(organizationId, club);

  @override
  Future<Club> update(String organizationId, Club club) =>
      _datasource.update(organizationId, club.id, club);

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Club no encontrado en el tenant.');
    await _datasource.delete(organizationId, id);
  }
}

final supabaseClubRepositoryProvider = Provider<ClubRepository>((ref) {
  return SupabaseClubRepository(SupabaseClubDatasource());
});
