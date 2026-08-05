import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/application/providers/control_table_providers.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/control_table/data/datasources/control_table_memory_data_source.dart';
import 'package:stream_basquet/features/control_table/data/repositories/control_table_repository_impl.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/control_table/domain/exceptions/control_table_exception.dart';
import 'package:stream_basquet/features/control_table/domain/services/clock_source.dart';
import 'package:stream_basquet/features/matches/presentation/providers/match_providers.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';

class _FakeClock implements ClockSource {
  _FakeClock(this.value);

  DateTime value;

  @override
  DateTime now() => value;
}

void main() {
  late ControlTableRepositoryImpl repository;
  late _FakeClock clock;
  late ProviderContainer container;

  setUp(() async {
    repository = ControlTableRepositoryImpl(ControlTableMemoryDataSource());
    await repository.createOrGet('org-test', _session());
    clock = _FakeClock(DateTime.utc(2026, 7, 29, 18));
    container = ProviderContainer(
      overrides: [
        controlTableRepositoryProvider.overrideWithValue(repository),
        clockSourceProvider.overrideWithValue(clock),
        activeOrganizationIdProvider.overrideWithValue('org-test'),
        activeOrganizationSettingsProvider.overrideWithValue(
          OrganizationSettings(organizationId: 'org-test'),
        ),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('initialize recupera sesiÃ³n existente y queda ready', () async {
    final provider = controlTableControllerProvider('match');
    container.listen(provider, (_, _) {});
    final value = await container.read(provider.future);
    expect(value.status, ControlTableStatus.ready);
    expect(value.id, 'control-match');
  });

  test(
    'controller maneja running, paused, score, timeout, undo y finish',
    () async {
      final provider = controlTableControllerProvider('match');
      container.listen(provider, (_, _) {});
      await container.read(provider.future);
      final controller = container.read(provider.notifier);

      await controller.startClock();
      expect(
        container.read(provider).value!.status,
        ControlTableStatus.running,
      );
      await controller.pauseClock();
      expect(container.read(provider).value!.status, ControlTableStatus.paused);
      await controller.addScore('home', 2);
      expect(container.read(provider).value!.score.home, 2);
      await controller.useTimeout('away');
      expect(container.read(provider).value!.awayTeam.timeoutsRemaining, 2);
      await controller.undoLastEvent();
      expect(container.read(provider).value!.awayTeam.timeoutsRemaining, 3);
      await controller.finishMatch();
      expect(container.read(provider).value!.isFinished, isTrue);
    },
  );

  test('doble acciÃ³n concurrente no duplica eventos', () async {
    final provider = controlTableControllerProvider('match');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final controller = container.read(provider.notifier);

    await Future.wait([
      controller.addScore('home', 1),
      controller.addScore('home', 1),
    ]);

    final value = container.read(provider).value!;
    expect(value.score.home, 1);
    expect(
      value.events.where((event) => event.type == MatchEventType.scoreAdded),
      hasLength(1),
    );
  });

  test('ID vacÃ­o produce error controlado sin crear sesiÃ³n', () async {
    final provider = controlTableControllerProvider('');
    container.listen(provider, (_, _) {});
    await expectLater(
      container.read(provider.future),
      throwsA(isA<ControlTableException>()),
    );
    await expectLater(
      repository.getByMatchId('org-test', ''),
      throwsArgumentError,
    );
  });

  test('ID de partido inexistente no crea datos al abrir la URL', () async {
    final missingContainer = ProviderContainer(
      overrides: [
        controlTableRepositoryProvider.overrideWithValue(repository),
        clockSourceProvider.overrideWithValue(clock),
        activeOrganizationIdProvider.overrideWithValue('org-test'),
        activeOrganizationSettingsProvider.overrideWithValue(
          OrganizationSettings(organizationId: 'org-test'),
        ),
        matchByIdProvider.overrideWith((ref, matchId) async => null),
      ],
    );
    addTearDown(missingContainer.dispose);
    final provider = controlTableControllerProvider('missing-match');
    missingContainer.listen(provider, (_, _) {});

    await expectLater(
      missingContainer.read(provider.future),
      throwsA(isA<ControlTableException>()),
    );
    expect(await repository.getByMatchId('org-test', 'missing-match'), isNull);
  });
}

ControlTableSession _session() {
  final now = DateTime.utc(2026, 7, 29);
  final home = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'home',
    rosterId: 'roster-home',
    convocationId: 'call-home',
    teamNameSnapshot: 'Local',
    players: [],
  );
  final away = ControlTableTeam(
    organizationId: 'org-test',
    teamId: 'away',
    rosterId: 'roster-away',
    convocationId: 'call-away',
    teamNameSnapshot: 'Visitante',
    players: [],
  );
  return ControlTableSession(
    id: 'control-match',
    organizationId: 'org-test',
    matchId: 'match',
    status: ControlTableStatus.ready,
    homeTeam: home,
    awayTeam: away,
    score: const ScoreState(),
    clock: GameClock.regulation(),
    period: const GamePeriod(),
    possession: PossessionSide.none,
    events: [
      MatchEvent(
        organizationId: 'org-test',
        id: 'control-match-event-1',
        matchId: 'match',
        sequence: 1,
        type: MatchEventType.sessionCreated,
        period: 1,
        gameClockRemaining: const Duration(minutes: 10),
        occurredAt: now,
        reversible: false,
      ),
    ],
    createdAt: now,
    updatedAt: now,
  );
}
