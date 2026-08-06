import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation_player.dart';
import 'package:stream_basquet/features/convocations/domain/enums/convocation_status.dart';

void main() {
  final createdAt = DateTime.utc(2026, 7, 29, 12);
  final confirmedAt = createdAt.add(const Duration(minutes: 2));
  final convocation = Convocation(
    id: 'conv-1',
    organizationId: 'org-test',
    matchId: 'match-1',
    rosterId: 'roster-1',
    teamId: 'team-1',
    status: ConvocationStatus.confirmed,
    players: const [
      ConvocationPlayer(
        membershipId: 'membership-1',
        playerId: 'player-1',
        shirtNumber: 7,
        isCaptain: true,
      ),
    ],
    createdAt: createdAt,
    updatedAt: confirmedAt,
    confirmedAt: confirmedAt,
  );

  test('exposes the selected captain and operational snapshot', () {
    expect(convocation.captainPlayerId, 'player-1');
    expect(convocation.players.single.membershipId, 'membership-1');
    expect(convocation.players.single.shirtNumber, 7);
    expect(convocation.players.single.selected, isTrue);
  });

  test('round-trips JSON without losing status or timestamps', () {
    final restored = Convocation.fromJson(convocation.toJson());

    expect(restored, convocation);
    expect(restored.confirmedAt, confirmedAt);
    expect(restored.players.single.isCaptain, isTrue);
  });
}
