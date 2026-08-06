import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../organizations/domain/enums/organization_module.dart';

import '../../../matches/presentation/providers/match_providers.dart';
import '../../../players/domain/entities/player.dart';
import '../../../players/presentation/providers/player_providers.dart';
import '../../../tournaments/domain/entities/roster.dart';
import '../../../tournaments/domain/entities/roster_membership.dart';
import '../../../tournaments/presentation/providers/tournament_providers.dart';
import '../../data/datasources/convocation_memory_data_source.dart';
import '../../data/repositories/convocation_repository_impl.dart';
import '../../domain/entities/convocation.dart';
import '../../domain/enums/convocation_status.dart';
import '../../domain/repositories/convocation_repository.dart';
import '../../domain/rules/convocation_rules.dart';

final convocationDataSourceProvider = Provider<ConvocationMemoryDataSource>(
  (ref) => ConvocationMemoryDataSource(),
);

final convocationRepositoryProvider = Provider<ConvocationRepository>((ref) {
  return ConvocationRepositoryImpl(ref.watch(convocationDataSourceProvider));
});

class ConvocationController extends AsyncNotifier<List<Convocation>> {
  @override
  Future<List<Convocation>> build() {
    requireActiveModule(ref, OrganizationModule.convocations);
    return ref
        .watch(convocationRepositoryProvider)
        .getAllByOrganization(_tenant());
  }

  Future<Convocation> create({
    required String matchId,
    required Roster roster,
  }) => createOrGetDraft(matchId: matchId, roster: roster);

  Future<Convocation> createOrGetDraft({
    required String matchId,
    required Roster roster,
  }) async {
    final match = await ref.read(matchByIdProvider(matchId).future);
    if (match == null) throw StateError('Partido no encontrado.');
    final repository = ref.read(convocationRepositoryProvider);
    final existing =
        (await repository.getAllByOrganization(_tenant()))
            .where(
              (item) =>
                  item.matchId == matchId &&
                  item.teamId == roster.teamId &&
                  item.rosterId == roster.id,
            )
            .firstOrNull;
    if (existing != null) return existing;
    if (roster.seasonId != match.seasonId) {
      throw StateError('El plantel no pertenece a la temporada del partido.');
    }
    final candidate = Convocation(
      id: 'conv-${DateTime.now().microsecondsSinceEpoch}',
      organizationId: _tenant(),
      matchId: matchId,
      rosterId: roster.id,
      teamId: roster.teamId,
    );
    ConvocationRules.validateCreate(
      candidate: candidate,
      matchStatus: match.status,
      existing: await repository.getAllByOrganization(_tenant()),
      matchTeamIds: [match.homeTeamId, match.awayTeamId],
    );
    final created = await repository.create(_tenant(), candidate);
    ref.invalidateSelf();
    return created;
  }

  Future<void> selectPlayers(String id, Iterable<String> membershipIds) async {
    final repository = ref.read(convocationRepositoryProvider);
    final convocation = await repository.getById(_tenant(), id);
    if (convocation == null) throw StateError('Convocatoria no encontrada.');
    final memberships = await ref.read(rosterMembershipListProvider.future);
    final players = ConvocationRules.selectPlayers(
      convocation: convocation,
      memberships: memberships,
      membershipIds: membershipIds,
    );
    await repository.update(
      _tenant(),
      convocation.copyWith(players: players, updatedAt: DateTime.now()),
    );
    ref.invalidateSelf();
  }

  Future<void> setCaptain(String id, String playerId) async {
    await _mutate(
      id,
      (convocation) => ConvocationRules.setCaptain(convocation, playerId),
    );
  }

  Future<void> transition(String id, ConvocationStatus status) async {
    await _mutate(
      id,
      (convocation) => ConvocationRules.transition(convocation, status),
    );
  }

  Future<void> _mutate(
    String id,
    Convocation Function(Convocation) mutation,
  ) async {
    final repository = ref.read(convocationRepositoryProvider);
    final current = await repository.getById(_tenant(), id);
    if (current == null) throw StateError('Convocatoria no encontrada.');
    await repository.update(_tenant(), mutation(current));
    ref.invalidateSelf();
  }

  String _tenant() =>
      ref.watch(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
}

final convocationListProvider =
    AsyncNotifierProvider<ConvocationController, List<Convocation>>(
      ConvocationController.new,
    );

final convocationsByMatchProvider =
    FutureProvider.family<List<Convocation>, String>((ref, matchId) async {
      final items = await ref.watch(convocationListProvider.future);
      return items.where((item) => item.matchId == matchId).toList();
    });

final convocationByMatchAndTeamProvider = Provider.family<
  AsyncValue<Convocation?>,
  ({String matchId, String teamId})
>((ref, key) {
  return ref
      .watch(convocationListProvider)
      .whenData(
        (items) =>
            items
                .where(
                  (item) =>
                      item.matchId == key.matchId && item.teamId == key.teamId,
                )
                .firstOrNull,
      );
});

final convocationByIdProvider = FutureProvider.family<Convocation?, String>((
  ref,
  id,
) async {
  final items = await ref.watch(convocationListProvider.future);
  return items.where((item) => item.id == id).firstOrNull;
});

class EligibleConvocationPlayer {
  const EligibleConvocationPlayer({
    required this.membership,
    required this.player,
  });

  final RosterMembership membership;
  final Player player;
}

final eligiblePlayersForRosterProvider =
    FutureProvider.family<List<EligibleConvocationPlayer>, String>((
      ref,
      rosterId,
    ) async {
      final memberships = await ref.watch(
        activeRosterMembersProvider(rosterId).future,
      );
      final players = await ref.watch(playerListProvider.future);
      final playersById = {for (final player in players) player.id: player};
      return memberships
          .where((membership) => playersById.containsKey(membership.playerId))
          .map(
            (membership) => EligibleConvocationPlayer(
              membership: membership,
              player: playersById[membership.playerId]!,
            ),
          )
          .toList();
    });
