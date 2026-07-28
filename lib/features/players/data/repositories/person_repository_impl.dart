import '../../domain/entities/person.dart';
import '../../domain/repositories/person_repository.dart';
import '../datasources/person_memory_data_source.dart';

class PersonRepositoryImpl implements PersonRepository {
  PersonRepositoryImpl({required this.dataSource});

  final PersonMemoryDataSource dataSource;

  @override
  Future<List<Person>> getAll() => dataSource.getAll();

  @override
  Future<Person?> getById(String id) => dataSource.getById(id);

  @override
  Future<Person> create(Person person) => dataSource.create(person);

  @override
  Future<Person> update(Person person) => dataSource.update(person);

  @override
  Future<void> delete(String id) => dataSource.delete(id);
}
