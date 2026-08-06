import '../../domain/entities/organization.dart';
import '../../domain/repositories/organization_repository.dart';
import '../../domain/services/organization_validator.dart';
import '../datasources/memory/memory_organization_datasource.dart';

/// Implementación en memoria del repositorio de organizaciones.
class OrganizationRepositoryImpl implements OrganizationRepository {
  OrganizationRepositoryImpl({
    required this.dataSource,
    this.validator = const OrganizationValidator(),
  });

  final MemoryOrganizationDatasource dataSource;
  final OrganizationValidator validator;

  @override
  Future<List<Organization>> getAll() async => dataSource.getAll().toList();

  @override
  Future<List<Organization>> getByUser(String userId) async {
    final all = dataSource.getAll();
    // En el modo memoria no filtramos por membresías aquí: la selección la
    // realiza el servicio de contexto usando memberships de autorización.
    return all.toList();
  }

  @override
  Future<Organization?> getById(String id) async => dataSource.getById(id);

  @override
  Future<Organization?> getBySlug(String slug) async =>
      dataSource.getBySlug(slug);

  @override
  Future<bool> existsBySlug(String slug) async =>
      dataSource.getBySlug(slug) != null;

  @override
  Future<Organization> create(Organization organization) async {
    validator.validate(organization);
    dataSource.save(organization);
    return organization;
  }

  @override
  Future<Organization> update(Organization organization) async {
    validator.validate(organization);
    dataSource.save(organization);
    return organization;
  }
}
