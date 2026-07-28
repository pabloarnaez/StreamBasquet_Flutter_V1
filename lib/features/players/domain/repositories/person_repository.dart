import '../entities/person.dart';

abstract class PersonRepository {
  Future<List<Person>> getAll();
  Future<Person?> getById(String id);
  Future<Person> create(Person person);
  Future<Person> update(Person person);
  Future<void> delete(String id);
}
