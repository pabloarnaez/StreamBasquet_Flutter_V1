import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../players/domain/entities/player.dart';
import '../../../players/presentation/providers/player_providers.dart';
import '../../data/datasources/roster_membership_memory_data_source.dart';
import '../../data/datasources/roster_memory_data_source.dart';
import '../../data/datasources/season_memory_data_source.dart';
import '../../data/repositories/roster_membership_repository_impl.dart';
import '../../data/repositories/roster_repository_impl.dart';
import '../../data/repositories/season_repository_impl.dart';
import '../../domain/entities/roster.dart';
import '../../domain/entities/roster_membership.dart';
import '../../domain/entities/season.dart';
import '../../domain/repositories/roster_membership_repository.dart';
import '../../domain/repositories/roster_repository.dart';
import '../../domain/repositories/season_repository.dart';
import '../../domain/services/roster_rules.dart';

final seasonRepositoryProvider = Provider<SeasonRepository>((ref) {
  return SeasonRepositoryImpl(dataSource: SeasonMemoryDataSource());
});

final rosterRepositoryProvider = Provider<RosterRepository>((ref) {
  return RosterRepositoryImpl(dataSource: RosterMemoryDataSource());
});

final rosterMembershipRepositoryProvider = Provider<RosterMembershipRepository>(
  (ref) {
    return RosterMembershipRepositoryImpl(
      dataSource: RosterMembershipMemoryDataSource(),
    );
  },
);

class SeasonListNotifier extends AsyncNotifier<List<Season>> {
  @override
  Future<List<Season>> build() {
    return ref.watch(seasonRepositoryProvider).getAll();
  }

  Future<Season> createSeason(Season season) async {
    RosterRules.validateSeason(season);
    final created = await ref.read(seasonRepositoryProvider).create(season);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateSeason(Season season) async {
    RosterRules.validateSeason(season);
    await ref.read(seasonRepositoryProvider).update(season);
    ref.invalidateSelf();
  }

  Future<void> archiveSeason(String id) async {
    await ref.read(seasonRepositoryProvider).delete(id);
    ref.invalidateSelf();
  }

  Future<void> deleteSeason(String id) => archiveSeason(id);
}

final seasonListProvider =
    AsyncNotifierProvider<SeasonListNotifier, List<Season>>(
      SeasonListNotifier.new,
    );

class RosterListNotifier extends AsyncNotifier<List<Roster>> {
  @override
  Future<List<Roster>> build() {
    return ref.watch(rosterRepositoryProvider).getAll();
  }

  Future<Roster> createRoster(Roster roster) async {
    final repository = ref.read(rosterRepositoryProvider);
    final rosters = await repository.getAll();
    RosterRules.validateRosterMutation(candidate: roster, rosters: rosters);
    final created = await repository.create(roster);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateRoster(Roster roster) async {
    final repository = ref.read(rosterRepositoryProvider);
    final existing = await repository.getById(roster.id);
    if (existing == null) {
      throw StateError('Plantel no encontrado.');
    }
    RosterRules.validateRosterMutation(
      candidate: roster,
      rosters: await repository.getAll(),
      existing: existing,
    );
    await repository.update(roster);
    ref.invalidateSelf();
  }

  Future<void> archiveRoster(String id) async {
    await ref.read(rosterRepositoryProvider).delete(id);
    ref.invalidateSelf();
  }

  Future<void> deleteRoster(String id) => archiveRoster(id);
}

final rosterListProvider =
    AsyncNotifierProvider<RosterListNotifier, List<Roster>>(
      RosterListNotifier.new,
    );

class RosterMembershipListNotifier
    extends AsyncNotifier<List<RosterMembership>> {
  @override
  Future<List<RosterMembership>> build() {
    return ref.watch(rosterMembershipRepositoryProvider).getAll();
  }

  Future<RosterMembership> createMembership(RosterMembership membership) async {
    final context = await _validationContext(membership);
    RosterRules.validateMembershipMutation(
      candidate: membership,
      roster: context.roster,
      season: context.season,
      memberships: context.memberships,
    );
    final created = await ref
        .read(rosterMembershipRepositoryProvider)
        .create(membership);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateMembership(RosterMembership membership) async {
    final repository = ref.read(rosterMembershipRepositoryProvider);
    final existing = await repository.getById(membership.id);
    if (existing == null) {
      throw StateError('Membresía no encontrada.');
    }
    final context = await _validationContext(membership);
    RosterRules.validateMembershipMutation(
      candidate: membership,
      roster: context.roster,
      season: context.season,
      memberships: context.memberships,
      existing: existing,
    );
    await repository.update(membership);
    ref.invalidateSelf();
  }

  Future<void> releaseMembership(String id, {DateTime? at}) async {
    final repository = ref.read(rosterMembershipRepositoryProvider);
    final membership = await repository.getById(id);
    if (membership == null) {
      throw StateError('Membresía no encontrada.');
    }
    final roster = await ref
        .read(rosterRepositoryProvider)
        .getById(membership.rosterId);
    if (roster == null) {
      throw StateError('Plantel no encontrado.');
    }
    final released = RosterRules.releaseMembership(
      membership: membership,
      roster: roster,
      at: at,
    );
    await repository.update(released);
    ref.invalidateSelf();
  }

  Future<void> deleteMembership(String id) => releaseMembership(id);

  Future<_MembershipValidationContext> _validationContext(
    RosterMembership membership,
  ) async {
    final roster = await ref
        .read(rosterRepositoryProvider)
        .getById(membership.rosterId);
    if (roster == null) {
      throw StateError('Plantel no encontrado.');
    }
    final season = await ref
        .read(seasonRepositoryProvider)
        .getById(roster.seasonId);
    if (season == null) {
      throw StateError('Temporada no encontrada.');
    }
    final memberships =
        await ref.read(rosterMembershipRepositoryProvider).getAll();
    return _MembershipValidationContext(
      roster: roster,
      season: season,
      memberships: memberships,
    );
  }
}

class _MembershipValidationContext {
  const _MembershipValidationContext({
    required this.roster,
    required this.season,
    required this.memberships,
  });

  final Roster roster;
  final Season season;
  final List<RosterMembership> memberships;
}

final rosterMembershipListProvider =
    AsyncNotifierProvider<RosterMembershipListNotifier, List<RosterMembership>>(
      RosterMembershipListNotifier.new,
    );

final rostersByTeamProvider = FutureProvider.family<List<Roster>, String>((
  ref,
  teamId,
) async {
  final rosters = await ref.watch(rosterListProvider.future);
  return rosters.where((roster) => roster.teamId == teamId).toList();
});

final rostersBySeasonProvider = FutureProvider.family<List<Roster>, String>((
  ref,
  seasonId,
) async {
  final rosters = await ref.watch(rosterListProvider.future);
  return rosters.where((roster) => roster.seasonId == seasonId).toList();
});

final activeRosterByTeamAndSeasonProvider =
    FutureProvider.family<Roster?, ({String teamId, String seasonId})>((
      ref,
      params,
    ) async {
      final rosters = await ref.watch(rosterListProvider.future);
      return RosterRules.activeRosterFor(
        rosters: rosters,
        teamId: params.teamId,
        seasonId: params.seasonId,
      );
    });

final rosterMembersProvider =
    FutureProvider.family<List<RosterMembership>, String>((
      ref,
      rosterId,
    ) async {
      final memberships = await ref.watch(rosterMembershipListProvider.future);
      return memberships
          .where((membership) => membership.rosterId == rosterId)
          .toList();
    });

final activeRosterMembersProvider = FutureProvider.family<
  List<RosterMembership>,
  String
>((ref, rosterId) async {
  final memberships = await ref.watch(rosterMembersProvider(rosterId).future);
  return memberships.where((membership) => membership.isCurrent).toList();
});

final availablePlayersForRosterProvider =
    FutureProvider.family<List<Player>, String>((ref, rosterId) async {
      final players = await ref.watch(playerListProvider.future);
      final memberships = await ref.watch(
        rosterMembersProvider(rosterId).future,
      );
      final memberIds =
          memberships.map((membership) => membership.playerId).toSet();
      return players.where((player) => !memberIds.contains(player.id)).toList();
    });

final activeTeamIdForPlayerProvider = FutureProvider.family<String?, String>((
  ref,
  playerId,
) async {
  final memberships = await ref.watch(rosterMembershipListProvider.future);
  final rosters = await ref.watch(rosterListProvider.future);
  final activeRosterIds =
      rosters
          .where((roster) => roster.isCurrent)
          .map((roster) => roster.id)
          .toSet();
  final membership =
      memberships
          .where(
            (item) =>
                item.playerId == playerId &&
                item.isCurrent &&
                activeRosterIds.contains(item.rosterId),
          )
          .firstOrNull;
  if (membership == null) return null;
  return rosters
      .where((roster) => roster.id == membership.rosterId)
      .firstOrNull
      ?.teamId;
});
