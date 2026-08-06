import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/live_match_events/domain/entities/live_match_models.dart';
import 'package:stream_basquet/features/live_match_events/domain/services/live_match_projector.dart';

import '../live_match_test_helper.dart';

void main() {
  const projector = LiveMatchProjector();

  test('proyecta score preservando identidad y secuencia fuente', () {
    final result =
        projector.project(
          matchEvent(2, MatchEventType.scoreAdded, teamId: 'home', value: 3),
          1,
          organizationId: 'org-test',
        )!;
    expect(result.type, PublicMatchEventType.scoreChanged);
    expect(result.sourceEventId, 'source-2');
    expect(result.sourceSequence, 2);
    expect(result.publicSequence, 1);
  });

  test('proyecta corrección con estado corrected', () {
    final result =
        projector.project(
          matchEvent(2, MatchEventType.scoreCorrected, value: 4),
          1,
          organizationId: 'org-test',
        )!;
    expect(result.type, PublicMatchEventType.correction);
    expect(result.status, PublicMatchEventStatus.corrected);
  });

  test('proyecta undo con trazabilidad', () {
    final result =
        projector.project(
          matchEvent(
            3,
            MatchEventType.eventUndone,
            metadata: {'eventId': 'source-2', 'sequence': 2},
          ),
          2,
          organizationId: 'org-test',
        )!;
    expect(result.type, PublicMatchEventType.eventReverted);
    expect(result.payload['eventId'], 'source-2');
    expect(result.status, PublicMatchEventStatus.reverted);
  });

  test('ignora eventos técnicos sin consumir secuencia pública', () {
    expect(
      projector.project(
        matchEvent(1, MatchEventType.sessionCreated),
        1,
        organizationId: 'org-test',
      ),
      isNull,
    );
    expect(
      projector.project(
        matchEvent(2, MatchEventType.clockReset),
        1,
        organizationId: 'org-test',
      ),
      isNull,
    );
  });

  test('snapshot usa nombres, dorsales y estado de sesión congelados', () {
    final snapshot = projector.snapshot(
      liveSession(),
      DateTime.utc(2026, 7, 29, 19),
    );
    expect(snapshot.homeTeam.name, 'Halcones');
    expect(snapshot.homeTeam.players.single.name, 'Ana Snapshot');
    expect(snapshot.homeTeam.players.single.jerseyNumber, 7);
    expect(snapshot.scoreboard.possessionTeamId, 'home');
    expect(snapshot.lastSourceSequence, 2);
  });
}
