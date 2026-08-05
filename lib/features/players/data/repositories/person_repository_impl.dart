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
    return dataSource.getById(_required(organizationId), _required(id));
  }

  @override
  Future<Person> create(String organizationId, Person person) =>
      dataSource.create(organizationId, person);

  @override
  Future<Person> update(String organizationId, Person person) async {
    if (await getById(organizationId, person.id) == null)
      throw StateError('Persona no encontrada en el tenant.');
    return dataSource.update(organizationId, person);
  }

  @override
  Future<void> delete(String organizationId, String id) async {
    if (await getById(organizationId, id) == null)
      throw StateError('Persona no encontrada en el tenant.');
    await dataSource.delete(organizationId, id);
  }
}

String _required(String value) {
  if (value.trim().isEmpty) throw ArgumentError.value(value);
  return value;
}
