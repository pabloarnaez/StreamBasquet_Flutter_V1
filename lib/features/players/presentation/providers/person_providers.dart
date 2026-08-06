import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../organizations/domain/enums/organization_module.dart';

import '../../data/datasources/person_memory_data_source.dart';
import '../../data/repositories/person_repository_impl.dart';
import '../../domain/entities/person.dart';
import '../../domain/repositories/person_repository.dart';

final personRepositoryProvider = Provider<PersonRepository>((ref) {
  return PersonRepositoryImpl(dataSource: PersonMemoryDataSource());
});

class PersonListNotifier extends AsyncNotifier<List<Person>> {
  @override
  Future<List<Person>> build() async {
    requireActiveModule(ref, OrganizationModule.players);
    final organizationId = ref.watch(activeOrganizationIdProvider);
    if (organizationId == null) throw StateError('Tenant activo requerido.');
    return ref
        .watch(personRepositoryProvider)
        .getAllByOrganization(organizationId);
  }

  Future<Person> createPerson(Person person) async {
    final repo = ref.read(personRepositoryProvider);
    final created = await repo.create(_activeOrganizationId(), person);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updatePerson(Person person) async {
    final repo = ref.read(personRepositoryProvider);
    await repo.update(_activeOrganizationId(), person);
    ref.invalidateSelf();
  }

  Future<void> deletePerson(String id) async {
    final repo = ref.read(personRepositoryProvider);
    final organizationId = ref.read(activeOrganizationIdProvider);
    if (organizationId == null) throw StateError('Tenant activo requerido.');
    await repo.delete(organizationId, id);
    ref.invalidateSelf();
  }

  String _activeOrganizationId() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
}

final personListProvider =
    AsyncNotifierProvider<PersonListNotifier, List<Person>>(
      PersonListNotifier.new,
    );
