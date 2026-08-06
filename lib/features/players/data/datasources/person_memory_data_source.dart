import '../../domain/entities/person.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../mock/mock_persons.dart';

class PersonMemoryDataSource {
  List<Person> _persons = [];

  PersonMemoryDataSource() {
    _persons = List.from(mockPersons);
  }

  Future<List<Person>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _persons.where((p) => p.organizationId == organizationId),
    );
  }

  Future<Person?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final person in _persons) {
      if (person.id == id && person.organizationId == organizationId)
        return person;
    }
    if (_persons.any((person) => person.id == id))
      throw const CrossTenantAccessDenied();
    return null;
  }

  Future<Person> create(String organizationId, Person person) async {
    _ensureTenant(organizationId, person);
    _persons.add(person);
    return person;
  }

  Future<Person> update(String organizationId, Person person) async {
    _ensureTenant(organizationId, person);
    final index = _persons.indexWhere(
      (p) => p.id == person.id && p.organizationId == organizationId,
    );
    if (index == -1) throw ResourceNotFoundInTenant('Person', person.id);
    _persons[index] = person;
    return person;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _persons.indexWhere(
      (p) => p.id == id && p.organizationId == organizationId,
    );
    if (index == -1) {
      if (_persons.any((p) => p.id == id))
        throw const CrossTenantAccessDenied();
      throw ResourceNotFoundInTenant('Person', id);
    }
    _persons.removeAt(index);
  }

  void _ensureTenant(String organizationId, Person entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
