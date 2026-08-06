import '../../domain/entities/club.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../mock/mock_clubs.dart';

class ClubMemoryDataSource {
  List<Club> _clubs = [];

  ClubMemoryDataSource() {
    _clubs = List.from(mockClubs);
  }

  Future<List<Club>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _clubs.where((c) => c.organizationId == organizationId),
    );
  }

  Future<Club?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final club in _clubs) {
      if (club.id == id && club.organizationId == organizationId) return club;
    }
    if (_clubs.any((club) => club.id == id)) {
      throw const CrossTenantAccessDenied();
    }
    return null;
  }

  Future<Club> create(String organizationId, Club club) async {
    _ensureTenant(organizationId, club);
    _clubs.add(club);
    return club;
  }

  Future<Club> update(String organizationId, Club club) async {
    _ensureTenant(organizationId, club);
    final index = _clubs.indexWhere(
      (c) => c.id == club.id && c.organizationId == organizationId,
    );
    if (index == -1) throw ResourceNotFoundInTenant('Club', club.id);
    _clubs[index] = club;
    return club;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _clubs.indexWhere(
      (c) => c.id == id && c.organizationId == organizationId,
    );
    if (index == -1) {
      if (_clubs.any((c) => c.id == id)) throw const CrossTenantAccessDenied();
      throw ResourceNotFoundInTenant('Club', id);
    }
    _clubs.removeAt(index);
  }

  void _ensureTenant(String organizationId, Club club) {
    requireOrganizationId(organizationId);
    if (club.organizationId != organizationId) throw const TenantMismatch();
  }
}
