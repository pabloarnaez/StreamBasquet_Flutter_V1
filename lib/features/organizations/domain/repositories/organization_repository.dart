import '../entities/organization.dart';

/// Contrato de acceso a organizaciones.
abstract interface class OrganizationRepository {
  Future<List<Organization>> getAll();

  /// Devuelve las organizaciones de las que [userId] es miembro.
  Future<List<Organization>> getByUser(String userId);

  Future<Organization?> getById(String id);

  Future<Organization?> getBySlug(String slug);

  Future<bool> existsBySlug(String slug);

  Future<Organization> create(Organization organization);

  Future<Organization> update(Organization organization);
}
