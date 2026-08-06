import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation.dart';
import 'package:stream_basquet/features/convocations/domain/enums/convocation_status.dart';
import 'package:stream_basquet/features/convocations/domain/rules/convocation_rules.dart';
import 'package:stream_basquet/features/matches/domain/enums/match_status.dart';
import 'package:stream_basquet/features/tournaments/domain/entities/roster_membership.dart';

void main() {
  group('ConvocationRules', () {
    test('rejects duplicate convocation for roster and match', () {
      expect(
        () => ConvocationRules.validateCreate(
          candidate: _call(id: 'two'),
          matchStatus: MatchStatus.scheduled,
          existing: [_call()],
        ),
        throwsStateError,
      );
    });

    test('rejects completed or cancelled match', () {
      for (final status in [MatchStatus.completed, MatchStatus.cancelled]) {
        expect(
          () => ConvocationRules.validateCreate(
            candidate: _call(),
            matchStatus: status,
            existing: const [],
          ),
          throwsStateError,
        );
      }
    });

    test('rejects a team that does not belong to the match', () {
      expect(
        () => ConvocationRules.validateCreate(
          candidate: _call(),
          matchStatus: MatchStatus.scheduled,
          existing: const [],
          matchTeamIds: const ['home', 'away'],
        ),
        throwsStateError,
      );
    });

    test('selects only active memberships and keeps shirt number', () {
      final players = ConvocationRules.selectPlayers(
        convocation: _call(),
        memberships: [_membership()],
        membershipIds: const ['membership-1'],
      );
      expect(players.single.playerId, 'player-1');
      expect(players.single.shirtNumber, 7);
    });

    test('rejects inactive membership', () {
      expect(
        () => ConvocationRules.selectPlayers(
          convocation: _call(),
          memberships: [_membership(isActive: false)],
          membershipIds: const ['membership-1'],
        ),
        throwsStateError,
      );
    });

    test('rejects duplicate selection', () {
      expect(
        () => ConvocationRules.selectPlayers(
          convocation: _call(),
          memberships: [_membership()],
          membershipIds: const ['membership-1', 'membership-1'],
        ),
        throwsStateError,
      );
    });

    test('confirmed and locked convocations are immutable', () {
      for (final status in [
        ConvocationStatus.confirmed,
        ConvocationStatus.locked,
      ]) {
        expect(
          () => ConvocationRules.selectPlayers(
            convocation: _call(status: status),
            memberships: [_membership()],
            membershipIds: const ['membership-1'],
          ),
          throwsStateError,
        );
      }
    });

    test('transitions draft to confirmed and confirmed to locked', () {
      final withPlayer = _call().copyWith(
        players: ConvocationRules.selectPlayers(
          convocation: _call(),
          memberships: [_membership()],
          membershipIds: const ['membership-1'],
        ),
      );
      final confirmed = ConvocationRules.transition(
        withPlayer,
        ConvocationStatus.confirmed,
      );
      final locked = ConvocationRules.transition(
        confirmed,
        ConvocationStatus.locked,
      );
      expect(locked.status, ConvocationStatus.locked);
    });

    test('captain must be selected', () {
      expect(
        () => ConvocationRules.setCaptain(_call(), 'missing'),
        throwsStateError,
      );
    });

    test('setting a captain leaves exactly one captain', () {
      final selected = _call().copyWith(
        players: ConvocationRules.selectPlayers(
          convocation: _call(),
          memberships: [
            _membership(),
            _membership(
              id: 'membership-2',
              playerId: 'player-2',
              shirtNumber: 8,
            ),
          ],
          membershipIds: const ['membership-1', 'membership-2'],
        ),
      );

      final first = ConvocationRules.setCaptain(selected, 'player-1');
      final second = ConvocationRules.setCaptain(first, 'player-2');

      expect(second.players.where((player) => player.isCaptain), hasLength(1));
      expect(second.captainPlayerId, 'player-2');
    });

    test('confirmation and locking preserve transition timestamps', () {
      final selected = _call().copyWith(
        players: ConvocationRules.selectPlayers(
          convocation: _call(),
          memberships: [_membership()],
          membershipIds: const ['membership-1'],
        ),
      );
      final confirmed = ConvocationRules.transition(
        selected,
        ConvocationStatus.confirmed,
      );
      final locked = ConvocationRules.transition(
        confirmed,
        ConvocationStatus.locked,
      );

      expect(confirmed.confirmedAt, isNotNull);
      expect(locked.confirmedAt, confirmed.confirmedAt);
      expect(locked.lockedAt, isNotNull);
    });
  });
}

Convocation _call({
  String id = 'one',
  ConvocationStatus status = ConvocationStatus.draft,
}) => Convocation(
  id: id,
  organizationId: 'org-test',
  matchId: 'match-1',
  rosterId: 'roster-1',
  teamId: '1',
  status: status,
);

RosterMembership _membership({
  String id = 'membership-1',
  String playerId = 'player-1',
  int shirtNumber = 7,
  bool isActive = true,
}) => RosterMembership(
  id: id,
  organizationId: 'org-test',
  rosterId: 'roster-1',
  playerId: playerId,
  shirtNumber: shirtNumber,
  joinedAt: DateTime(2026),
  isActive: isActive,
);
