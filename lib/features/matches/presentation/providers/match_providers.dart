import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../organizations/domain/enums/organization_module.dart';

import '../../data/datasources/match_memory_data_source.dart';
import '../../data/repositories/match_repository_impl.dart';
import '../../domain/entities/match.dart';
import '../../domain/enums/match_status.dart';
import '../../domain/repositories/match_repository.dart';
import '../../domain/rules/match_rules.dart';

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepositoryImpl(dataSource: MatchMemoryDataSource());
});

class MatchListNotifier extends AsyncNotifier<List<Match>> {
  @override
  Future<List<Match>> build() {
    requireActiveModule(ref, OrganizationModule.matches);
    return ref.watch(matchRepositoryProvider).getAllByOrganization(_tenant());
  }

  Future<Match> createMatch(Match match) async {
    MatchRules.validateCreate(match);
    final repo = ref.read(matchRepositoryProvider);
    final existing = await repo.getAllByOrganization(_tenant());
    MatchRules.validateScheduleConflict(
      candidate: match,
      existingMatches: existing,
    );
    MatchRules.validateTeamTimeConflict(
      candidate: match,
      existingMatches: existing,
    );
    final created = await repo.create(_tenant(), match);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateMatch(Match match) async {
    final repo = ref.read(matchRepositoryProvider);
    final existingAll = await repo.getAllByOrganization(_tenant());
    MatchRules.validateScheduleConflict(
      candidate: match,
      existingMatches: existingAll,
    );
    MatchRules.validateTeamTimeConflict(
      candidate: match,
      existingMatches: existingAll,
    );
    await repo.update(_tenant(), match);
    ref.invalidateSelf();
  }

  Future<void> transitionStatus(String id, MatchStatus newStatus) async {
    final repo = ref.read(matchRepositoryProvider);
    final match = await repo.getById(_tenant(), id);
    if (match == null) throw StateError('Partido no encontrado.');
    MatchRules.validateStatusTransition(match: match, newStatus: newStatus);
    final updated = match.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );
    await repo.update(_tenant(), updated);
    ref.invalidateSelf();
  }

  Future<void> cancelMatch(String id, String reason) async {
    final repo = ref.read(matchRepositoryProvider);
    final match = await repo.getById(_tenant(), id);
    if (match == null) throw StateError('Partido no encontrado.');
    final cancelled = MatchRules.cancelMatch(match: match, reason: reason);
    await repo.update(_tenant(), cancelled);
    ref.invalidateSelf();
  }

  Future<void> rescheduleMatch(
    String id, {
    required DateTime newDateTime,
    String? newVenue,
  }) async {
    final repo = ref.read(matchRepositoryProvider);
    final match = await repo.getById(_tenant(), id);
    if (match == null) throw StateError('Partido no encontrado.');
    final rescheduled = MatchRules.rescheduleMatch(
      match: match,
      newDateTime: newDateTime,
      newVenue: newVenue,
    );
    await repo.update(_tenant(), rescheduled);
    ref.invalidateSelf();
  }

  Future<void> deleteMatch(String id) async {
    await ref.read(matchRepositoryProvider).delete(_tenant(), id);
    ref.invalidateSelf();
  }

  String _tenant() =>
      ref.watch(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
}

final matchListProvider = AsyncNotifierProvider<MatchListNotifier, List<Match>>(
  MatchListNotifier.new,
);

final matchByIdProvider = FutureProvider.family<Match?, String>((
  ref,
  matchId,
) async {
  final matches = await ref.watch(matchListProvider.future);
  return matches.where((m) => m.id == matchId).firstOrNull;
});

final matchesBySeasonProvider = FutureProvider.family<List<Match>, String>((
  ref,
  seasonId,
) async {
  final matches = await ref.watch(matchListProvider.future);
  return matches.where((m) => m.seasonId == seasonId).toList();
});

final matchesByTeamProvider = FutureProvider.family<List<Match>, String>((
  ref,
  teamId,
) async {
  final matches = await ref.watch(matchListProvider.future);
  return matches
      .where((m) => m.homeTeamId == teamId || m.awayTeamId == teamId)
      .toList();
});

final upcomingMatchesProvider = FutureProvider<List<Match>>((ref) async {
  final matches = await ref.watch(matchListProvider.future);
  final now = DateTime.now();
  return matches
      .where(
        (m) =>
            m.scheduledAt.isAfter(now) &&
            (m.status == MatchStatus.scheduled ||
                m.status == MatchStatus.postponed),
      )
      .toList();
});

final matchesByStatusProvider = FutureProvider.family<List<Match>, MatchStatus>(
  (ref, status) async {
    final matches = await ref.watch(matchListProvider.future);
    return matches.where((m) => m.status == status).toList();
  },
);
