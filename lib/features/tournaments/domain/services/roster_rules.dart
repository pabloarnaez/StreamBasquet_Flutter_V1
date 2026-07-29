import '../entities/roster.dart';
import '../entities/roster_membership.dart';
import '../entities/season.dart';

class RosterRules {
  const RosterRules._();

  static void validateSeason(Season season) {
    season.validate();
  }

  static void validateRosterMutation({
    required Roster candidate,
    required Iterable<Roster> rosters,
    Roster? existing,
  }) {
    if (existing?.isLocked ?? false) {
      throw StateError(
        'Un plantel cerrado o archivado no acepta modificaciones.',
      );
    }

    if (candidate.isCurrent) {
      final duplicate = rosters.any(
        (roster) =>
            roster.id != candidate.id &&
            roster.teamId == candidate.teamId &&
            roster.seasonId == candidate.seasonId &&
            roster.isCurrent,
      );
      if (duplicate) {
        throw StateError(
          'Ya existe un plantel activo para este equipo y temporada.',
        );
      }
    }
  }

  static void validateMembershipMutation({
    required RosterMembership candidate,
    required Roster roster,
    required Season season,
    required Iterable<RosterMembership> memberships,
    RosterMembership? existing,
  }) {
    candidate.validate();

    if (roster.isLocked) {
      throw StateError(
        'Un plantel cerrado o archivado no acepta modificaciones.',
      );
    }
    if (existing == null && !season.acceptsNewMemberships) {
      throw StateError(
        'Una temporada completada o archivada no acepta nuevas altas.',
      );
    }

    final rosterMemberships = memberships.where(
      (membership) => membership.rosterId == candidate.rosterId,
    );
    final duplicatedPlayer = rosterMemberships.any(
      (membership) =>
          membership.id != candidate.id &&
          membership.playerId == candidate.playerId,
    );
    if (duplicatedPlayer) {
      throw StateError('El jugador ya pertenece a este plantel.');
    }

    if (candidate.shirtNumber != null) {
      final duplicatedShirt = rosterMemberships.any(
        (membership) =>
            membership.id != candidate.id &&
            membership.shirtNumber == candidate.shirtNumber,
      );
      if (duplicatedShirt) {
        throw StateError('El dorsal ya está asignado en este plantel.');
      }
    }
  }

  static RosterMembership releaseMembership({
    required RosterMembership membership,
    required Roster roster,
    DateTime? at,
  }) {
    if (roster.isLocked) {
      throw StateError(
        'Un plantel cerrado o archivado no acepta modificaciones.',
      );
    }
    return membership.release(at: at);
  }

  static Roster? activeRosterFor({
    required Iterable<Roster> rosters,
    required String teamId,
    required String seasonId,
  }) {
    for (final roster in rosters) {
      if (roster.teamId == teamId &&
          roster.seasonId == seasonId &&
          roster.isCurrent) {
        return roster;
      }
    }
    return null;
  }
}
