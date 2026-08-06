import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/core/errors/tenant_exception.dart';
import 'package:stream_basquet/features/audit/domain/entities/audit_entry.dart';
import 'package:stream_basquet/features/clubs/data/datasources/club_memory_data_source.dart';
import 'package:stream_basquet/features/clubs/domain/entities/club.dart';
import 'package:stream_basquet/features/clubs/domain/entities/team.dart';
import 'package:stream_basquet/features/convocations/domain/entities/convocation.dart';
import 'package:stream_basquet/features/control_table/domain/entities/control_table_models.dart';
import 'package:stream_basquet/features/live_match_events/domain/entities/live_match_models.dart';
import 'package:stream_basquet/features/matches/domain/entities/match.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/players/domain/entities/person.dart';
import 'package:stream_basquet/features/players/domain/entities/player.dart';
import 'package:stream_basquet/features/remote_sync/domain/entities/remote_sync_models.dart';

void main() {
  group('organizationId runtime boundary', () {
    test('Club rechaza tenant vacío y JSON sin tenant', () {
      expect(
        () => Club(id: 'club', organizationId: '', name: 'Club'),
        throwsA(isA<InvalidOrganizationId>()),
      );
      expect(
        () => Club.fromJson(const {'id': 'club', 'name': 'Club'}),
        throwsA(isA<TenantContextRequired>()),
      );
    });

    test('Team, Player, Match y Convocation rechazan tenant vacío', () {
      expect(
        () => Team(id: 'team', organizationId: '', name: 'Team'),
        throwsA(isA<InvalidOrganizationId>()),
      );
      final person = Person(
        id: 'person',
        organizationId: 'org-a',
        firstName: 'Ana',
        lastName: 'Uno',
      );
      expect(
        () => Player(id: 'player', organizationId: '', person: person),
        throwsA(isA<InvalidOrganizationId>()),
      );
      expect(
        () => Match(
          id: 'match',
          organizationId: '',
          seasonId: 'season',
          homeTeamId: 'home',
          awayTeamId: 'away',
          scheduledAt: DateTime.utc(2026),
        ),
        throwsA(isA<InvalidOrganizationId>()),
      );
      expect(
        () => Convocation(
          id: 'call',
          organizationId: '',
          matchId: 'match',
          rosterId: 'roster',
          teamId: 'team',
        ),
        throwsA(isA<InvalidOrganizationId>()),
      );
    });

    test(
      'ControlTablePlayer, PublicMatchEvent y RemoteSyncSession validan tenant',
      () {
        expect(
          () => ControlTablePlayer(
            organizationId: '',
            playerId: 'player',
            displayNameSnapshot: 'Ana',
            jerseyNumberSnapshot: 7,
            isCaptain: false,
          ),
          throwsA(isA<InvalidOrganizationId>()),
        );
        expect(
          () => PublicMatchEvent(
            id: 'event',
            organizationId: '',
            matchId: 'match',
            sourceEventId: 'source',
            sourceSequence: 1,
            publicSequence: 1,
            type: PublicMatchEventType.matchStarted,
            period: 1,
            gameClockRemaining: Duration.zero,
            occurredAt: DateTime.utc(2026),
            payload: const {},
          ),
          throwsA(isA<InvalidOrganizationId>()),
        );
        expect(
          () => RemoteSyncSession(
            organizationId: '',
            matchId: 'match',
            status: RemoteSyncStatus.idle,
            localSourceSequence: 0,
            remoteSourceSequence: 0,
            pendingCount: 0,
            failedCount: 0,
            retryCount: 0,
            connectionState: RemoteConnectionState.offline,
          ),
          throwsA(isA<InvalidOrganizationId>()),
        );
      },
    );

    test('AuditEntry y OrganizationSettings rechazan tenant vacío', () {
      expect(
        () => AuditEntry(
          id: 'audit',
          organizationId: '',
          action: 'read',
          resourceType: 'club',
        ),
        throwsA(isA<InvalidOrganizationId>()),
      );
      expect(
        () => OrganizationSettings(organizationId: ''),
        throwsA(isA<InvalidOrganizationId>()),
      );
    });
  });

  group('Club datasource tenant boundary', () {
    test('filtra antes de devolver y niega lectura cross-tenant', () async {
      final datasource = ClubMemoryDataSource();
      final clubs = await datasource.getByOrganization('org-a');
      expect(clubs, isNotEmpty);
      expect(
        clubs.every((club) => club.organizationId == 'org-a'),
        isTrue,
      );
      final foreign =
          (await datasource.getByOrganization('org-b')).first;
      await expectLater(
        datasource.getById('org-a', foreign.id),
        throwsA(isA<CrossTenantAccessDenied>()),
      );
    });

    test('update y delete cross-tenant fallan con error tipado', () async {
      final datasource = ClubMemoryDataSource();
      final foreign =
          (await datasource.getByOrganization('org-b')).first;
      await expectLater(
        datasource.update('org-a', foreign),
        throwsA(isA<TenantMismatch>()),
      );
      await expectLater(
        datasource.delete('org-a', foreign.id),
        throwsA(isA<CrossTenantAccessDenied>()),
      );
    });
  });
}
