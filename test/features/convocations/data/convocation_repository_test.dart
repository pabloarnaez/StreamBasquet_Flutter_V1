import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/convocations/data/datasources/convocation_memory_data_source.dart';
import 'package:stream_basquet/features/convocations/data/repositories/convocation_repository_impl.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation.dart';

void main() {
  late ConvocationRepositoryImpl repository;

  setUp(() {
    repository = ConvocationRepositoryImpl(ConvocationMemoryDataSource());
  });

  test('creates, reads by match and updates a convocation', () async {
    final created = await repository.create(
      'org-test',
      _call('repository-test'),
    );

    expect(await repository.getById('org-test', created.id), created);
    expect(
      (await repository.getByMatch('org-test', 'match-repository')).single,
      created,
    );

    final updated = created.copyWith(updatedAt: DateTime.utc(2026, 7, 29));
    expect(await repository.update('org-test', updated), updated);
  });

  test('rejects a duplicate identifier and missing update', () async {
    final convocation = _call('repository-duplicate');
    await repository.create('org-test', convocation);

    expect(() => repository.create('org-test', convocation), throwsStateError);
    expect(
      () => repository.update('org-test', _call('repository-missing')),
      throwsStateError,
    );
  });

  test('reuses the draft for the same match and roster', () async {
    final first = await repository.create('org-test', _call('draft-first'));
    final second = await repository.create('org-test', _call('draft-second'));

    expect(second.id, first.id);
    expect(
      await repository.getByMatch('org-test', 'match-repository'),
      hasLength(1),
    );
  });
}

Convocation _call(String id) => Convocation(
  id: id,
  organizationId: 'org-test',
  matchId: 'match-repository',
  rosterId: 'roster-repository',
  teamId: 'team-repository',
);
