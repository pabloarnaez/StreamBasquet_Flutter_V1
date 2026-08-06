import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/tournaments/data/datasources/roster_membership_memory_data_source.dart';
import 'package:stream_basquet/features/tournaments/domain/entities/roster.dart';
import 'package:stream_basquet/features/tournaments/domain/entities/roster_membership.dart';
import 'package:stream_basquet/features/tournaments/domain/entities/season.dart';
import 'package:stream_basquet/features/tournaments/domain/enums/roster_status.dart';
import 'package:stream_basquet/features/tournaments/domain/enums/season_status.dart';
import 'package:stream_basquet/features/tournaments/domain/services/roster_rules.dart';

void main() {
  group('Season', () {
    test('rechaza una fecha de inicio igual o posterior a la fecha de fin', () {
      final season = _season(
        startDate: DateTime(2026, 12, 31),
        endDate: DateTime(2026, 1, 1),
      );

      expect(() => RosterRules.validateSeason(season), throwsArgumentError);
    });

    test('acepta una temporada con rango de fechas vÃ¡lido', () {
      final season = _season(
        startDate: DateTime(2026, 1, 1),
        endDate: DateTime(2026, 12, 31),
      );

      expect(() => RosterRules.validateSeason(season), returnsNormally);
    });
  });

  group('RosterMembership', () {
    test('rechaza un jugador duplicado dentro del mismo plantel', () {
      final existing = _membership(id: 'membership-1', playerId: 'player-1');
      final duplicate = _membership(id: 'membership-2', playerId: 'player-1');

      expect(
        () => RosterRules.validateMembershipMutation(
          candidate: duplicate,
          roster: _roster(),
          season: _season(),
          memberships: [existing],
        ),
        throwsStateError,
      );
    });

    test('rechaza un dorsal duplicado dentro del mismo plantel', () {
      final existing = _membership(
        id: 'membership-1',
        playerId: 'player-1',
        shirtNumber: 7,
      );
      final duplicate = _membership(
        id: 'membership-2',
        playerId: 'player-2',
        shirtNumber: 7,
      );

      expect(
        () => RosterRules.validateMembershipMutation(
          candidate: duplicate,
          roster: _roster(),
          season: _season(),
          memberships: [existing],
        ),
        throwsStateError,
      );
    });

    test(
      'la baja lÃ³gica conserva el registro y completa su historial',
      () async {
        final dataSource = RosterMembershipMemoryDataSource();
        final membership = _membership(
          id: 'membership-logical-delete',
          playerId: 'player-logical-delete',
          shirtNumber: 99,
        );
        await dataSource.create('org-test', membership);

        await dataSource.delete('org-test', membership.id);

        final stored = await dataSource.getById('org-test', membership.id);
        expect(stored, isNotNull);
        expect(stored!.isActive, isFalse);
        expect(stored.leftAt, isNotNull);
        expect(stored.isCurrent, isFalse);
      },
    );

    test('rechaza una baja anterior a la fecha de alta', () {
      final membership = _membership().copyWith(leftAt: DateTime(2026, 2, 1));

      expect(membership.validate, throwsArgumentError);
    });

    test('rechaza altas en una temporada completada', () {
      expect(
        () => RosterRules.validateMembershipMutation(
          candidate: _membership(),
          roster: _roster(),
          season: _season(status: SeasonStatus.completed, isActive: false),
          memberships: const [],
        ),
        throwsStateError,
      );
    });

    test('permite membresÃ­a sin dorsal (shirtNumber null)', () {
      expect(
        () => RosterRules.validateMembershipMutation(
          candidate: _membership(shirtNumber: null),
          roster: _roster(),
          season: _season(),
          memberships: const [],
        ),
        returnsNormally,
      );
    });
  });

  group('Roster', () {
    test('permite crear un roster en draft sin duplicados activos', () {
      final candidate = _roster(id: 'roster-new', status: RosterStatus.draft);

      expect(
        () => RosterRules.validateRosterMutation(
          candidate: candidate,
          rosters: const [],
        ),
        returnsNormally,
      );
    });

    test('bloquea modificaciones cuando el plantel estÃ¡ cerrado', () {
      final closed = _roster(status: RosterStatus.closed, isActive: false);

      expect(
        () => RosterRules.validateRosterMutation(
          candidate: closed.copyWith(name: 'Nombre modificado'),
          rosters: [closed],
          existing: closed,
        ),
        throwsStateError,
      );
    });

    test('selecciona el roster activo del equipo y la temporada', () {
      final closed = _roster(
        id: 'closed',
        status: RosterStatus.closed,
        isActive: false,
      );
      final active = _roster(id: 'active');

      final selected = RosterRules.activeRosterFor(
        rosters: [closed, active],
        teamId: active.teamId,
        seasonId: active.seasonId,
      );

      expect(selected, active);
    });

    test('rechaza mÃ¡s de un roster activo para equipo y temporada', () {
      final existing = _roster(id: 'roster-1');
      final duplicate = _roster(id: 'roster-2');

      expect(
        () => RosterRules.validateRosterMutation(
          candidate: duplicate,
          rosters: [existing],
        ),
        throwsStateError,
      );
    });
  });
}

Season _season({
  DateTime? startDate,
  DateTime? endDate,
  SeasonStatus status = SeasonStatus.active,
  bool isActive = true,
}) {
  return Season(
    id: 'season-1',
    organizationId: 'org-test',
    name: 'Temporada 2026',
    startDate: startDate ?? DateTime(2026, 1, 1),
    endDate: endDate ?? DateTime(2026, 12, 31),
    status: status,
    isActive: isActive,
  );
}

Roster _roster({
  String id = 'roster-1',
  RosterStatus status = RosterStatus.active,
  bool isActive = true,
}) {
  return Roster(
    id: id,
    organizationId: 'org-test',
    teamId: 'team-1',
    seasonId: 'season-1',
    name: 'Plantel 2026',
    status: status,
    isActive: isActive,
  );
}

RosterMembership _membership({
  String id = 'membership-1',
  String playerId = 'player-1',
  int? shirtNumber = 7,
}) {
  return RosterMembership(
    id: id,
    organizationId: 'org-test',
    rosterId: 'roster-1',
    playerId: playerId,
    shirtNumber: shirtNumber,
    joinedAt: DateTime(2026, 3, 1),
  );
}
