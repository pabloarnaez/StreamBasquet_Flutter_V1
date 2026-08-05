import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/matches/data/datasources/match_memory_data_source.dart';
import 'package:stream_basquet/features/matches/data/repositories/match_repository_impl.dart';
import 'package:stream_basquet/features/matches/domain/entities/match.dart';
import 'package:stream_basquet/features/matches/domain/enums/match_status.dart';
import 'package:stream_basquet/features/matches/domain/repositories/match_repository.dart';
import 'package:stream_basquet/features/matches/domain/rules/match_rules.dart';

void main() {
  final baseTime = DateTime(2026, 7, 1, 20, 0);

  group('MatchRules - CreaciÃ³n', () {
    test('no permite que un equipo juegue contra sÃ­ mismo', () {
      final match = _match(homeTeamId: 'team-1', awayTeamId: 'team-1');
      expect(() => MatchRules.validateCreate(match), throwsStateError);
    });

    test('no permite datos obligatorios vacÃ­os', () {
      final match = _match(homeTeamId: '', awayTeamId: '', seasonId: '');
      expect(() => MatchRules.validateCreate(match), throwsStateError);
    });

    test('permite crear un partido vÃ¡lido', () {
      final match = _match();
      expect(() => MatchRules.validateCreate(match), returnsNormally);
    });
  });

  group('MatchRules - Transiciones de estado', () {
    test(
      'permite flujo normal draft â†’ scheduled â†’ inProgress â†’ completed',
      () {
        expect(
          MatchRules.isTransitionAllowed(
            MatchStatus.draft,
            MatchStatus.scheduled,
          ),
          isTrue,
        );
        expect(
          MatchRules.isTransitionAllowed(
            MatchStatus.scheduled,
            MatchStatus.inProgress,
          ),
          isTrue,
        );
        expect(
          MatchRules.isTransitionAllowed(
            MatchStatus.inProgress,
            MatchStatus.completed,
          ),
          isTrue,
        );
      },
    );

    test('no permite transiciÃ³n invÃ¡lida: completed â†’ draft', () {
      expect(
        MatchRules.isTransitionAllowed(
          MatchStatus.completed,
          MatchStatus.draft,
        ),
        isFalse,
      );
    });

    test('no permite transiciÃ³n invÃ¡lida: cancelled â†’ inProgress', () {
      expect(
        MatchRules.isTransitionAllowed(
          MatchStatus.cancelled,
          MatchStatus.inProgress,
        ),
        isFalse,
      );
    });

    test('permite scheduled â†’ postponed â†’ scheduled', () {
      expect(
        MatchRules.isTransitionAllowed(
          MatchStatus.scheduled,
          MatchStatus.postponed,
        ),
        isTrue,
      );
      expect(
        MatchRules.isTransitionAllowed(
          MatchStatus.postponed,
          MatchStatus.scheduled,
        ),
        isTrue,
      );
    });

    test('permite draft â†’ cancelled y scheduled â†’ cancelled', () {
      expect(
        MatchRules.isTransitionAllowed(
          MatchStatus.draft,
          MatchStatus.cancelled,
        ),
        isTrue,
      );
      expect(
        MatchRules.isTransitionAllowed(
          MatchStatus.scheduled,
          MatchStatus.cancelled,
        ),
        isTrue,
      );
    });

    test('lanza error en transiciÃ³n invÃ¡lida con mensaje claro', () {
      final match = _match(status: MatchStatus.completed);
      expect(
        () => MatchRules.validateStatusTransition(
          match: match,
          newStatus: MatchStatus.draft,
        ),
        throwsStateError,
      );
    });
  });

  group('MatchRules - CancelaciÃ³n', () {
    test('cancelar guarda motivo y fecha', () {
      final match = _match(status: MatchStatus.scheduled);
      final cancelled = MatchRules.cancelMatch(
        match: match,
        reason: 'Problemas de logÃ­stica',
      );

      expect(cancelled.status, MatchStatus.cancelled);
      expect(cancelled.cancelledAt, isNotNull);
      expect(cancelled.cancellationReason, 'Problemas de logÃ­stica');
    });

    test('no permite cancelar un partido completado', () {
      final match = _match(status: MatchStatus.completed);
      expect(
        () => MatchRules.cancelMatch(match: match, reason: 'Motivo'),
        throwsStateError,
      );
    });

    test('no permite cancelar sin motivo', () {
      final match = _match(status: MatchStatus.scheduled);
      expect(
        () => MatchRules.cancelMatch(match: match, reason: ''),
        throwsStateError,
      );
    });
  });

  group('MatchRules - Partido duplicado', () {
    test('no permite crear dos partidos con mismos equipos y misma fecha', () {
      final existing = _match(id: 'match-1');
      final duplicate = _match(id: 'match-2');
      expect(
        () => MatchRules.validateScheduleConflict(
          candidate: duplicate,
          existingMatches: [existing],
        ),
        throwsStateError,
      );
    });

    test('permite crear partido con mismos equipos pero distinta fecha', () {
      final existing = _match(id: 'match-1');
      final differentTime = _match(
        id: 'match-2',
        scheduledAt: DateTime(2026, 8, 1, 20, 0),
      );
      expect(
        () => MatchRules.validateScheduleConflict(
          candidate: differentTime,
          existingMatches: [existing],
        ),
        returnsNormally,
      );
    });
  });

  group('MatchRules - Conflicto de fecha para un equipo', () {
    test(
      'detecta conflicto cuando el mismo equipo juega dos partidos a la misma hora',
      () {
        final existing = _match(
          id: 'match-1',
          homeTeamId: 'team-1',
          awayTeamId: 'team-2',
        );
        final conflict = _match(
          id: 'match-2',
          homeTeamId: 'team-1',
          awayTeamId: 'team-3',
        );
        expect(
          () => MatchRules.validateTeamTimeConflict(
            candidate: conflict,
            existingMatches: [existing],
          ),
          throwsStateError,
        );
      },
    );

    test('no detecta conflicto si el equipo juega en distinta fecha', () {
      final existing = _match(
        id: 'match-1',
        homeTeamId: 'team-1',
        scheduledAt: baseTime,
      );
      final noConflict = _match(
        id: 'match-2',
        homeTeamId: 'team-1',
        awayTeamId: 'team-3',
        scheduledAt: DateTime(2026, 8, 1, 20, 0),
      );
      expect(
        () => MatchRules.validateTeamTimeConflict(
          candidate: noConflict,
          existingMatches: [existing],
        ),
        returnsNormally,
      );
    });
  });

  group('MatchRules - ReprogramaciÃ³n', () {
    test('reprogramar actualiza scheduledAt', () {
      final match = _match(status: MatchStatus.scheduled);
      final newDate = DateTime(2026, 8, 10, 18, 0);
      final rescheduled = MatchRules.rescheduleMatch(
        match: match,
        newDateTime: newDate,
      );

      expect(rescheduled.scheduledAt, newDate);
    });

    test('reprogramar desde postponed pasa a scheduled', () {
      final match = _match(status: MatchStatus.postponed);
      final newDate = DateTime(2026, 8, 10, 18, 0);
      final rescheduled = MatchRules.rescheduleMatch(
        match: match,
        newDateTime: newDate,
      );

      expect(rescheduled.scheduledAt, newDate);
      expect(rescheduled.status, MatchStatus.scheduled);
    });

    test('no permite reprogramar un partido completado', () {
      final match = _match(status: MatchStatus.completed);
      expect(
        () => MatchRules.rescheduleMatch(
          match: match,
          newDateTime: DateTime(2026, 8, 10),
        ),
        throwsStateError,
      );
    });
  });

  group('MatchRepository - CRUD bÃ¡sico', () {
    test('crea y recupera un partido', () async {
      final repo = _repo();
      final match = _match(id: 'test-1');
      await repo.create('org-test', match);

      final result = await repo.getById('org-test', 'test-1');
      expect(result, isNotNull);
      expect(result!.id, 'test-1');
    });

    test('getAll retorna todos los partidos', () async {
      final repo = _repo();
      await repo.create('org-test', _match(id: 'listed'));
      final all = await repo.getAllByOrganization('org-test');
      expect(all.length, greaterThanOrEqualTo(1));
    });

    test('getBySeason filtra correctamente', () async {
      final repo = _repo();
      final bySeason = await repo.getBySeason('org-test', 'season-1');
      expect(bySeason.every((m) => m.seasonId == 'season-1'), isTrue);
    });

    test('getByTeam filtra por equipo', () async {
      final repo = _repo();
      final byTeam = await repo.getByTeam('org-test', 'team-1');
      expect(
        byTeam.every(
          (m) => m.homeTeamId == 'team-1' || m.awayTeamId == 'team-1',
        ),
        isTrue,
      );
    });
  });
}

Match _match({
  String id = 'match-test',
  String seasonId = 'season-1',
  String homeTeamId = 'team-1',
  String awayTeamId = 'team-2',
  DateTime? scheduledAt,
  String? venue = 'Estadio Test',
  MatchStatus status = MatchStatus.draft,
}) {
  return Match(
    id: id,
    organizationId: 'org-test',
    seasonId: seasonId,
    homeTeamId: homeTeamId,
    awayTeamId: awayTeamId,
    scheduledAt: scheduledAt ?? DateTime(2026, 7, 1, 20, 0),
    venue: venue,
    status: status,
  );
}

MatchRepository _repo() {
  return MatchRepositoryImpl(dataSource: MatchMemoryDataSource());
}
