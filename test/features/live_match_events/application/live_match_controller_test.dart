import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/application/providers/control_table_providers.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/control_table/data/datasources/control_table_memory_data_source.dart';
import 'package:stream_basquet/features/control_table/data/repositories/control_table_repository_impl.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/live_match_events/application/providers/live_match_providers.dart';
import 'package:stream_basquet/features/live_match_events/data/datasources/live_match_memory_data_source.dart';
import 'package:stream_basquet/features/live_match_events/data/repositories/live_match_repository_impl.dart';
import 'package:stream_basquet/features/live_match_events/domain/entities/live_match_models.dart';
import 'package:stream_basquet/features/live_match_events/domain/exceptions/live_match_exception.dart';

import '../live_match_test_helper.dart';

void main() {
  late ControlTableRepositoryImpl controlRepository;
  late LiveMatchRepositoryImpl liveRepository;
  late ProviderContainer container;

  setUp(() async {
    controlRepository = ControlTableRepositoryImpl(
      ControlTableMemoryDataSource(),
    );
    liveRepository = LiveMatchRepositoryImpl(LiveMatchMemoryDataSource());
    await controlRepository.createOrGet('org-test', liveSession());
    container = ProviderContainer(
      overrides: [
        activeOrganizationIdProvider.overrideWithValue('org-test'),
        controlTableRepositoryProvider.overrideWithValue(controlRepository),
        liveMatchRepositoryProvider.overrideWithValue(liveRepository),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('initialize publica snapshot y eventos una sola vez', () async {
    final provider = liveMatchControllerProvider('match');
    container.listen(provider, (_, _) {});
    final feed = await container.read(provider.future);
    expect(feed.snapshot.matchId, 'match');
    expect(feed.events, hasLength(1));
    expect(feed.status, LiveMatchFeedStatus.live);
  });

  test('reconnect conserva estado y reconstruye idempotente', () async {
    final provider = liveMatchControllerProvider('match');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    await container.read(provider.notifier).reconnect();
    final feed = container.read(provider).value!;
    expect(feed.events, hasLength(1));
    expect(feed.status, LiveMatchFeedStatus.live);
  });

  test('suscripciÃ³n reacciona a eventos nuevos de Mesa de Control', () async {
    final provider = liveMatchControllerProvider('match');
    container.listen(provider, (_, _) {});
    final initial = await container.read(provider.future);
    final updatedFeed = Completer<LiveMatchFeed>();
    container.listen(provider, (_, next) {
      final value = next.valueOrNull;
      if (value != null &&
          value.events.length == initial.events.length + 1 &&
          !updatedFeed.isCompleted) {
        updatedFeed.complete(value);
      }
    });
    await controlRepository.save(
      'org-test',
      liveSession(
        events: [
          ...liveSession().events,
          matchEvent(3, MatchEventType.timeoutUsed, teamId: 'away'),
        ],
      ),
    );
    final updated = await updatedFeed.future;
    expect(updated.events.length, initial.events.length + 1);
    expect(updated.events.last.type, PublicMatchEventType.timeoutUsed);
  });

  test('match sin mesa produce error y no crea feed', () async {
    final provider = liveMatchControllerProvider('missing');
    container.listen(provider, (_, _) {});
    await expectLater(
      container.read(provider.future),
      throwsA(isA<LiveMatchException>()),
    );
    expect(await liveRepository.getSnapshot('org-test', 'missing'), isNull);
  });

  test('initialize y subscribe concurrentes no duplican eventos', () async {
    final provider = liveMatchControllerProvider('match');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final controller = container.read(provider.notifier);

    await Future.wait([
      controller.initialize(),
      controller.initialize(),
      controller.subscribe(),
      controller.subscribe(),
    ]);
    final updatedFeed = Completer<LiveMatchFeed>();
    container.listen(provider, (_, next) {
      final value = next.valueOrNull;
      if (value?.snapshot.lastSourceSequence == 3 && !updatedFeed.isCompleted) {
        updatedFeed.complete(value);
      }
    });
    await controlRepository.save(
      'org-test',
      liveSession(
        events: [
          ...liveSession().events,
          matchEvent(3, MatchEventType.clockPaused),
        ],
      ),
    );
    final feed = await updatedFeed.future;
    expect(feed.events.map((event) => event.sourceSequence), [2, 3]);
  });

  test('gap reactivo expone estado sequenceGap y luego se recupera', () async {
    final provider = liveMatchControllerProvider('match');
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    final gap = Completer<LiveMatchFeed>();
    final recovery = Completer<LiveMatchFeed>();
    container.listen(provider, (_, next) {
      final value = next.valueOrNull;
      if (value?.status == LiveMatchFeedStatus.sequenceGap &&
          !gap.isCompleted) {
        gap.complete(value);
      }
      if (gap.isCompleted &&
          value?.status == LiveMatchFeedStatus.live &&
          !recovery.isCompleted) {
        recovery.complete(value);
      }
    });
    await controlRepository.save(
      'org-test',
      liveSession(
        events: [
          matchEvent(1, MatchEventType.sessionCreated),
          matchEvent(3, MatchEventType.scoreAdded),
        ],
      ),
    );
    await gap.future;
    expect(
      container.read(provider).value!.status,
      LiveMatchFeedStatus.sequenceGap,
    );

    await controlRepository.save('org-test', liveSession());
    final recovered = await recovery.future;
    expect(recovered.events, hasLength(1));
  });
}
