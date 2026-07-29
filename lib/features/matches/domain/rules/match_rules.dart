import '../enums/match_status.dart';
import '../entities/match.dart' as match_entity;

class MatchRules {
  const MatchRules._();

  /// Allowed state transitions.
  /// Draft → Scheduled → InProgress → Completed
  /// Draft → Cancelled
  /// Scheduled → Postponed → Scheduled
  /// Scheduled → Cancelled
  /// Postponed → Cancelled
  static bool isTransitionAllowed(MatchStatus from, MatchStatus to) {
    if (from == to) return true;

    switch (from) {
      case MatchStatus.draft:
        return to == MatchStatus.scheduled || to == MatchStatus.cancelled;
      case MatchStatus.scheduled:
        return to == MatchStatus.inProgress ||
            to == MatchStatus.postponed ||
            to == MatchStatus.cancelled;
      case MatchStatus.postponed:
        return to == MatchStatus.scheduled || to == MatchStatus.cancelled;
      case MatchStatus.inProgress:
        return to == MatchStatus.completed;
      case MatchStatus.cancelled:
      case MatchStatus.completed:
        return false;
    }
  }

  static String invalidTransitionMessage(MatchStatus from, MatchStatus to) {
    return 'No se puede cambiar de ${from.displayName} a ${to.displayName}.';
  }

  static void validateCreate(match_entity.Match match) {
    final errors = <String>[];

    if (match.homeTeamId.isEmpty) {
      errors.add('El equipo local es obligatorio.');
    }
    if (match.awayTeamId.isEmpty) {
      errors.add('El equipo visitante es obligatorio.');
    }
    if (match.seasonId.isEmpty) {
      errors.add('La temporada es obligatoria.');
    }
    if (match.sameOpponent) {
      errors.add('Un equipo no puede jugar contra sí mismo.');
    }

    if (errors.isNotEmpty) {
      throw StateError(errors.join(' '));
    }
  }

  static void validateScheduleConflict({
    required match_entity.Match candidate,
    required Iterable<match_entity.Match> existingMatches,
  }) {
    for (final existing in existingMatches) {
      if (existing.id == candidate.id) continue;
      final sameTeams =
          existing.homeTeamId == candidate.homeTeamId &&
          existing.awayTeamId == candidate.awayTeamId;
      final sameReversed =
          existing.homeTeamId == candidate.awayTeamId &&
          existing.awayTeamId == candidate.homeTeamId;
      final sameTime = existing.scheduledAt == candidate.scheduledAt;
      if ((sameTeams || sameReversed) && sameTime) {
        throw StateError(
          'Ya existe un partido con los mismos equipos en la misma fecha y hora.',
        );
      }
    }
  }

  static void validateTeamTimeConflict({
    required match_entity.Match candidate,
    required Iterable<match_entity.Match> existingMatches,
  }) {
    for (final existing in existingMatches) {
      if (existing.id == candidate.id) continue;
      if (existing.scheduledAt != candidate.scheduledAt) continue;
      if (existing.homeTeamId == candidate.homeTeamId ||
          existing.awayTeamId == candidate.homeTeamId ||
          existing.homeTeamId == candidate.awayTeamId ||
          existing.awayTeamId == candidate.awayTeamId) {
        throw StateError(
          'El equipo ya tiene un partido programado en esa fecha y hora.',
        );
      }
    }
  }

  static void validateStatusTransition({
    required match_entity.Match match,
    required MatchStatus newStatus,
  }) {
    if (!isTransitionAllowed(match.status, newStatus)) {
      throw StateError(invalidTransitionMessage(match.status, newStatus));
    }
  }

  static match_entity.Match cancelMatch({
    required match_entity.Match match,
    required String reason,
  }) {
    if (reason.trim().isEmpty) {
      throw StateError('El motivo de cancelación es obligatorio.');
    }
    if (!match.isCancellable) {
      throw StateError(
        'Un partido ${match.status.displayName} no puede cancelarse.',
      );
    }
    return match.copyWith(
      status: MatchStatus.cancelled,
      cancelledAt: DateTime.now(),
      cancellationReason: reason.trim(),
      updatedAt: DateTime.now(),
    );
  }

  static match_entity.Match rescheduleMatch({
    required match_entity.Match match,
    required DateTime newDateTime,
    String? newVenue,
  }) {
    if (!match.isRescheduleable) {
      throw StateError(
        'Un partido ${match.status.displayName} no puede reprogramarse.',
      );
    }
    return match.copyWith(
      scheduledAt: newDateTime,
      venue: newVenue ?? match.venue,
      status:
          match.status == MatchStatus.postponed
              ? MatchStatus.scheduled
              : match.status,
      updatedAt: DateTime.now(),
    );
  }
}
