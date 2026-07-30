import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/application/providers/control_table_providers.dart';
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
    await controlRepository.createOrGet(liveSession());
    container = ProviderContainer(
      overrides: [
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

  test('suscripción reacciona a eventos nuevos de Mesa de Control', () async {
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
    expect(await liveRepository.getSnapshot('missing'), isNull);
  });
}
