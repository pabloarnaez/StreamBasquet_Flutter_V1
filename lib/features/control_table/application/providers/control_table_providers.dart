import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../organizations/domain/enums/organization_module.dart';

import '../../../clubs/presentation/providers/club_providers.dart';
import '../../../convocations/domain/entities/convocation.dart';
import '../../../convocations/domain/enums/convocation_status.dart';
import '../../../convocations/presentation/providers/convocation_providers.dart';
import '../../../matches/presentation/providers/match_providers.dart';
import '../../../players/presentation/providers/player_providers.dart';
import '../../data/datasources/control_table_memory_data_source.dart';
import '../../data/repositories/control_table_repository_impl.dart';
import '../../domain/entities/control_table_models.dart';
import '../../domain/exceptions/control_table_exception.dart';
import '../../domain/repositories/control_table_repository.dart';
import '../../domain/services/clock_source.dart';
import '../../domain/services/control_table_service.dart';

final clockSourceProvider = Provider<ClockSource>(
  (ref) => const SystemClockSource(),
);

final controlTableDataSourceProvider = Provider<ControlTableMemoryDataSource>(
  (ref) => ControlTableMemoryDataSource(),
);

final controlTableRepositoryProvider = Provider<ControlTableRepository>(
  (ref) =>
      ControlTableRepositoryImpl(ref.watch(controlTableDataSourceProvider)),
);

final lockedConvocationsReadinessProvider =
    FutureProvider.family<LockedConvocationsReadiness, String>((
      ref,
      matchId,
    ) async {
      final match = await ref.watch(matchByIdProvider(matchId).future);
      if (match == null) {
        return const LockedConvocationsReadiness(
          ready: false,
          message: 'Partido no encontrado.',
        );
      }
      final convocations = await ref.watch(
        convocationsByMatchProvider(matchId).future,
      );
      final home = _forTeam(convocations, match.homeTeamId);
      final away = _forTeam(convocations, match.awayTeamId);
      final missing = <String>[
        if (home?.status != ConvocationStatus.locked) 'local',
        if (away?.status != ConvocationStatus.locked) 'visitante',
      ];
      return LockedConvocationsReadiness(
        ready: missing.isEmpty,
        message:
            missing.isEmpty
                ? 'Mesa disponible.'
                : 'Falta convocatoria locked: ${missing.join(' y ')}.',
        home: home,
        away: away,
      );
    });

Convocation? _forTeam(List<Convocation> items, String teamId) =>
    items.where((item) => item.teamId == teamId).firstOrNull;

class LockedConvocationsReadiness {
  const LockedConvocationsReadiness({
    required this.ready,
    required this.message,
    this.home,
    this.away,
  });

  final bool ready;
  final String message;
  final Convocation? home;
  final Convocation? away;
}

class ControlTableController
    extends AutoDisposeFamilyAsyncNotifier<ControlTableSession, String> {
  bool _operating = false;

  ControlTableService get _service =>
      ControlTableService(ref.read(clockSourceProvider));

  @override
  Future<ControlTableSession> build(String arg) async {
    requireActiveModule(ref, OrganizationModule.controlTable);
    if (arg.trim().isEmpty) {
      throw const ControlTableException('ID de partido inválido.');
    }
    final repository = ref.watch(controlTableRepositoryProvider);
    final existing = await repository.getByMatchId(_tenant(), arg);
    if (existing != null) return existing;
    return initialize();
  }

  Future<ControlTableSession> initialize() async {
    final match = await ref.read(matchByIdProvider(arg).future);
    if (match == null) {
      throw const ControlTableException('Partido no encontrado.');
    }
    final readiness = await ref.read(
      lockedConvocationsReadinessProvider(arg).future,
    );
    if (!readiness.ready) {
      throw ControlTableException(readiness.message);
    }
    final teams = await ref.read(teamListProvider.future);
    final players = await ref.read(playerListProvider.future);
    final session = _service.createSession(
      id: 'control-${match.id}',
      organizationId: _tenant(),
      matchId: match.id,
      homeTeamId: match.homeTeamId,
      awayTeamId: match.awayTeamId,
      homeConvocation: readiness.home,
      awayConvocation: readiness.away,
      snapshots: ControlTableSnapshotData(
        teamNames: {for (final team in teams) team.id: team.name},
        playerNames: {
          for (final player in players) player.id: player.person.fullName,
        },
        personIds: {for (final player in players) player.id: player.person.id},
      ),
    );
    return ref
        .read(controlTableRepositoryProvider)
        .createOrGet(session.organizationId, session);
  }

  String _tenant() =>
      ref.watch(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));

  Future<void> startClock() => _mutate(_service.startClock);
  Future<void> pauseClock() => _mutate(_service.pauseClock);
  Future<void> resumeClock() => _mutate(_service.startClock);
  Future<void> tick() => _mutate(_service.tick);
  Future<void> addScore(String teamId, int points) =>
      _mutate((session) => _service.addScore(session, teamId, points));
  Future<void> correctScore(String teamId, int value) =>
      _mutate((session) => _service.correctScore(session, teamId, value));
  Future<void> addTeamFoul(String teamId) =>
      _mutate((session) => _service.addTeamFoul(session, teamId));
  Future<void> correctTeamFouls(String teamId, int value) =>
      _mutate((session) => _service.correctTeamFouls(session, teamId, value));
  Future<void> useTimeout(String teamId) =>
      _mutate((session) => _service.useTimeout(session, teamId));
  Future<void> changePossession(PossessionSide side) =>
      _mutate((session) => _service.changePossession(session, side));
  Future<void> endPeriod() => _mutate(_service.endPeriod);
  Future<void> advancePeriod() => _mutate(_service.advancePeriod);
  Future<void> resetClock() => _mutate(_service.resetClock);
  Future<void> undoLastEvent() => _mutate(_service.undoLastEvent);
  Future<void> finishMatch() => _mutate(_service.finishMatch);

  Future<void> _mutate(
    ControlTableSession Function(ControlTableSession) operation,
  ) async {
    if (_operating) return;
    _operating = true;
    try {
      final current = state.valueOrNull ?? await future;
      final updated = operation(current);
      if (identical(current, updated)) return;
      final saved = await ref
          .read(controlTableRepositoryProvider)
          .save(updated.organizationId, updated);
      state = AsyncData(saved);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    } finally {
      _operating = false;
    }
  }
}

final controlTableControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ControlTableController, ControlTableSession, String>(
      ControlTableController.new,
    );

final controlTableByMatchProvider =
    StreamProvider.family<ControlTableSession?, String>((ref, matchId) {
      final organizationId = ref.watch(activeOrganizationIdProvider);
      if (organizationId == null) return const Stream.empty();
      return ref
          .watch(controlTableRepositoryProvider)
          .watchByMatchId(organizationId, matchId);
    });
