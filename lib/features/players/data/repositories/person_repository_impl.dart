import '../../domain/entities/person.dart';
import '../../domain/repositories/person_repository.dart';
import '../datasources/person_memory_data_source.dart';

class PersonRepositoryImpl implements PersonRepository {
  PersonRepositoryImpl({required this.dataSource});

  final PersonMemoryDataSource dataSource;

  @override
  Future<List<Person>> getAllByOrganization(String organizationId) =>
      dataSource.getByOrganization(_required(organizationId));

  @override
  Future<Person?> getById(String organizationId, String id) async {
    final item = await dataSource.getById(_required(id));
    return item?.organizationId == _required(organizationId) ? item : null;
  }

  @override
  Future<Person> create(Person person) => dataSource.create(person);

  @override
  Future<Person> update(Person person) async {
    if (await getById(person.organizationId, person.id) == null)
      throw StateError('Persona no encontrada en el tenant.');
    return dataSource.update(person);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Persona no encontrada en el tenant.');
    await dataSource.delete(id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
