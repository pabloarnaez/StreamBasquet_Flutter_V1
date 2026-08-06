import '../../domain/entities/convocation.dart';
import '../../domain/entities/convocation_player.dart';

final mockConvocations = [
  Convocation(
    id: 'convocation-1',
    matchId: 'match-1',
    rosterId: 'roster-1',
    teamId: '1',
    organizationId: 'org-a',
    players: const [
      ConvocationPlayer(
        membershipId: 'rm-1',
        playerId: '1',
        shirtNumber: 7,
        isCaptain: true,
      ),
      ConvocationPlayer(membershipId: 'rm-2', playerId: '2', shirtNumber: 10),
    ],
  ),
];
