import '../../domain/entities/match.dart';

final List<Match> mockMatches = [
  Match(
    id: '1',
    homeTeamId: '1',
    awayTeamId: '3',
    startTime: DateTime(2026, 8, 15, 20, 0),
    status: 'scheduled',
    venueId: '1',
    tournamentId: null,
  ),
  Match(
    id: '2',
    homeTeamId: '4',
    awayTeamId: '1',
    startTime: DateTime(2026, 8, 22, 21, 0),
    status: 'scheduled',
    venueId: null,
    tournamentId: null,
  ),
  Match(
    id: '3',
    homeTeamId: '5',
    awayTeamId: '2',
    startTime: DateTime(2026, 8, 29, 20, 30),
    status: 'scheduled',
    venueId: null,
    tournamentId: null,
  ),
];
