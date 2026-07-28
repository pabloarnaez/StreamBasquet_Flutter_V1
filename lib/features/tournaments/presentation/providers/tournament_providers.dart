import 'package:flutter_riverpod/flutter_riverpod.dart';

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

// ─────────────────────────────────────────────────────────────
// Repository Providers
// ─────────────────────────────────────────────────────────────

final seasonRepositoryProvider = Provider<SeasonRepository>((ref) {
  return SeasonRepositoryImpl(dataSource: SeasonMemoryDataSource());
});

final rosterRepositoryProvider = Provider<RosterRepository>((ref) {
  return RosterRepositoryImpl(dataSource: RosterMemoryDataSource());
});

final rosterMembershipRepositoryProvider =
    Provider<RosterMembershipRepository>((ref) {
  return RosterMembershipRepositoryImpl(
      dataSource: RosterMembershipMemoryDataSource());
});

// ─────────────────────────────────────────────────────────────
// Season Notifier & Provider
// ─────────────────────────────────────────────────────────────

class SeasonListNotifier extends AsyncNotifier<List<Season>> {
  @override
  Future<List<Season>> build() async {
    return ref.watch(seasonRepositoryProvider).getAll();
  }

  Future<Season> createSeason(Season season) async {
    final repo = ref.read(seasonRepositoryProvider);
    final created = await repo.create(season);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateSeason(Season season) async {
    final repo = ref.read(seasonRepositoryProvider);
    await repo.update(season);
    ref.invalidateSelf();
  }

  Future<void> deleteSeason(String id) async {
    final repo = ref.read(seasonRepositoryProvider);
    await repo.delete(id);
    ref.invalidateSelf();
  }
}

final seasonListProvider =
    AsyncNotifierProvider<SeasonListNotifier, List<Season>>(
        SeasonListNotifier.new);

// ─────────────────────────────────────────────────────────────
// Roster Notifier & Provider
// ─────────────────────────────────────────────────────────────

class RosterListNotifier extends AsyncNotifier<List<Roster>> {
  @override
  Future<List<Roster>> build() async {
    return ref.watch(rosterRepositoryProvider).getAll();
  }

  Future<Roster> createRoster(Roster roster) async {
    final repo = ref.read(rosterRepositoryProvider);
    final created = await repo.create(roster);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateRoster(Roster roster) async {
    final repo = ref.read(rosterRepositoryProvider);
    await repo.update(roster);
    ref.invalidateSelf();
  }

  Future<void> deleteRoster(String id) async {
    final repo = ref.read(rosterRepositoryProvider);
    await repo.delete(id);
    ref.invalidateSelf();
  }
}

final rosterListProvider =
    AsyncNotifierProvider<RosterListNotifier, List<Roster>>(
        RosterListNotifier.new);

// ─────────────────────────────────────────────────────────────
// RosterMembership Notifier & Provider
// ─────────────────────────────────────────────────────────────

class RosterMembershipListNotifier
    extends AsyncNotifier<List<RosterMembership>> {
  @override
  Future<List<RosterMembership>> build() async {
    return ref.watch(rosterMembershipRepositoryProvider).getAll();
  }

  Future<RosterMembership> createMembership(
      RosterMembership membership) async {
    final repo = ref.read(rosterMembershipRepositoryProvider);
    final created = await repo.create(membership);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateMembership(RosterMembership membership) async {
    final repo = ref.read(rosterMembershipRepositoryProvider);
    await repo.update(membership);
    ref.invalidateSelf();
  }

  Future<void> deleteMembership(String id) async {
    final repo = ref.read(rosterMembershipRepositoryProvider);
    await repo.delete(id);
    ref.invalidateSelf();
  }
}

final rosterMembershipListProvider =
    AsyncNotifierProvider<RosterMembershipListNotifier,
        List<RosterMembership>>(RosterMembershipListNotifier.new);

// ─────────────────────────────────────────────────────────────
// Derived Providers
// ─────────────────────────────────────────────────────────────

final rostersByTeamProvider =
    FutureProvider.family<List<Roster>, String>((ref, teamId) async {
  final repo = ref.read(rosterRepositoryProvider);
  return repo.getByTeamId(teamId);
});

final rostersBySeasonProvider =
    FutureProvider.family<List<Roster>, String>((ref, seasonId) async {
  final repo = ref.read(rosterRepositoryProvider);
  return repo.getBySeasonId(seasonId);
});

final activeRosterByTeamAndSeasonProvider =
    FutureProvider.family<Roster?, ({String teamId, String seasonId})>(
        (ref, params) async {
  final repo = ref.read(rosterRepositoryProvider);
  return repo.getActiveRoster(params.teamId, params.seasonId);
});

final rosterMembersProvider = FutureProvider.family<List<RosterMembership>,
    String>((ref, rosterId) async {
  final repo = ref.read(rosterMembershipRepositoryProvider);
  return repo.getByRosterId(rosterId);
});

final activeRosterMembersProvider = FutureProvider.family<
    List<RosterMembership>, String>((ref, rosterId) async {
  final repo = ref.read(rosterMembershipRepositoryProvider);
  return repo.getActiveByRosterId(rosterId);
});
