import '../../../matches/domain/enums/match_status.dart';
import '../../../tournaments/domain/entities/roster_membership.dart';
import '../entities/convocation.dart';
import '../entities/convocation_player.dart';
import '../enums/convocation_status.dart';

abstract final class ConvocationRules {
  static void validateCreate({
    required Convocation candidate,
    required MatchStatus matchStatus,
    required Iterable<Convocation> existing,
    Iterable<String>? matchTeamIds,
  }) {
    if (matchStatus == MatchStatus.cancelled ||
        matchStatus == MatchStatus.completed) {
      throw StateError(
        'Un partido cancelado o finalizado no admite convocatorias.',
      );
    }
    if (matchTeamIds != null && !matchTeamIds.contains(candidate.teamId)) {
      throw StateError('El equipo no pertenece al partido.');
    }
    if (existing.any(
      (item) =>
          item.matchId == candidate.matchId &&
          item.rosterId == candidate.rosterId,
    )) {
      throw StateError('Ya existe una convocatoria para este plantel.');
    }
  }

  static List<ConvocationPlayer> selectPlayers({
    required Convocation convocation,
    required Iterable<RosterMembership> memberships,
    required Iterable<String> membershipIds,
    int maxPlayers = 12,
  }) {
    _ensureEditable(convocation);
    final eligible = {
      for (final membership in memberships)
        if (membership.isCurrent && membership.rosterId == convocation.rosterId)
          membership.id: membership,
    };
    final selectedIds = membershipIds.toSet();
    if (selectedIds.length != membershipIds.length) {
      throw StateError('No se puede convocar un jugador duplicado.');
    }
    if (selectedIds.length > maxPlayers) {
      throw StateError('La convocatoria admite hasta $maxPlayers jugadores.');
    }
    return selectedIds.map((id) {
      final membership = eligible[id];
      if (membership == null) {
        throw StateError('La membresía $id no está activa en este plantel.');
      }
      return ConvocationPlayer(
        membershipId: membership.id,
        playerId: membership.playerId,
        shirtNumber: membership.shirtNumber,
      );
    }).toList();
  }

  static Convocation setCaptain(Convocation convocation, String playerId) {
    _ensureEditable(convocation);
    if (!convocation.players.any((player) => player.playerId == playerId)) {
      throw StateError('El capitán debe estar convocado.');
    }
    return convocation.copyWith(
      players:
          convocation.players
              .map(
                (player) =>
                    player.copyWith(isCaptain: player.playerId == playerId),
              )
              .toList(),
      updatedAt: DateTime.now(),
    );
  }

  static Convocation transition(
    Convocation convocation,
    ConvocationStatus target,
  ) {
    final allowed =
        (convocation.status == ConvocationStatus.draft &&
            target == ConvocationStatus.confirmed) ||
        (convocation.status == ConvocationStatus.confirmed &&
            target == ConvocationStatus.locked);
    if (!allowed) {
      throw StateError(
        'No se puede cambiar de ${convocation.status.displayName} '
        'a ${target.displayName}.',
      );
    }
    if (target == ConvocationStatus.confirmed && convocation.players.isEmpty) {
      throw StateError('No se puede confirmar una convocatoria vacía.');
    }
    final now = DateTime.now();
    return convocation.copyWith(
      status: target,
      updatedAt: now,
      confirmedAt: target == ConvocationStatus.confirmed ? now : null,
      lockedAt: target == ConvocationStatus.locked ? now : null,
    );
  }

  static void _ensureEditable(Convocation convocation) {
    if (!convocation.isEditable) {
      throw StateError('Solo una convocatoria en borrador puede modificarse.');
    }
  }
}
