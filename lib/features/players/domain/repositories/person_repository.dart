import '../entities/person.dart';

abstract class PersonRepository {
  Future<List<Person>> getAllByOrganization(String organizationId);
  Future<Person?> getById(String organizationId, String id);
  Future<Person> create(Person person);
  Future<Person> update(Person person);
  Future<void> delete(String organizationId, String id);
}
