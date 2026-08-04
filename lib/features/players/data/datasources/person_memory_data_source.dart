import '../../domain/entities/person.dart';
import '../mock/mock_persons.dart';

class PersonMemoryDataSource {
  List<Person> _persons = [];

  PersonMemoryDataSource() {
    _persons = List.from(mockPersons);
  }

  Future<List<Person>> getAll() async => List.unmodifiable(_persons);

  Future<List<Person>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _persons.where((p) => p.organizationId == organizationId),
    );
  }

  Future<Person?> getById(String id) async {
    for (final person in _persons) {
      if (person.id == id) return person;
    }
    return null;
  }

  Future<Person> create(Person person) async {
    _persons.add(person);
    return person;
  }

  Future<Person> update(Person person) async {
    final index = _persons.indexWhere((p) => p.id == person.id);
    if (index != -1) {
      _persons[index] = person;
    }
    return person;
  }

  Future<void> delete(String id) async {
    _persons.removeWhere((p) => p.id == id);
  }
}
