import 'package:stream_basquet/features/audit/domain/entities/audit_entry.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation.dart';
import 'package:stream_basquet/features/convocations/domain/enums/convocation_status.dart';
import 'package:stream_basquet/features/matches/domain/entities/match.dart';
import 'package:stream_basquet/features/matches/domain/enums/match_status.dart';

Match makeMatch({
  required String id,
  required String tenant,
  required DateTime scheduledAt,
  String homeTeamId = 'team-home',
  String awayTeamId = 'team-away',
  String? venue,
  MatchStatus status = MatchStatus.scheduled,
}) {
  return Match(
    id: id,
    organizationId: tenant,
    seasonId: 'season-1',
    homeTeamId: homeTeamId,
    awayTeamId: awayTeamId,
    scheduledAt: scheduledAt,
    venue: venue,
    status: status,
  );
}

Convocation makeConvocation({
  required String id,
  required String tenant,
  required String matchId,
  required String teamId,
  ConvocationStatus status = ConvocationStatus.draft,
}) {
  return Convocation(
    id: id,
    organizationId: tenant,
    matchId: matchId,
    rosterId: 'roster-1',
    teamId: teamId,
    status: status,
  );
}

AuditEntry makeAudit({
  required String id,
  required String tenant,
  required String action,
  required DateTime createdAt,
  String? userId,
}) {
  return AuditEntry(
    id: id,
    organizationId: tenant,
    userId: userId,
    action: action,
    resourceType: 'match',
    createdAt: createdAt,
  );
}
