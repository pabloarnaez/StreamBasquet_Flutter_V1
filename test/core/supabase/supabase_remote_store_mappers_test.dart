import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/supabase/supabase_remote_store.dart';
import 'package:stream_basquet/features/authorization/domain/entities/organization_membership.dart';

void main() {
  group('SupabaseRemoteStore.mapOrganizationRow', () {
    test('mapea fila snake_case a camelCase sin valores nulos', () {
      final mapped = SupabaseRemoteStore.mapOrganizationRow({
        'id': 'org-1',
        'name': 'Club A',
        'slug': 'club-a',
        'legal_name': 'Club A SRL',
        'status': 'active',
        'created_at': '2026-01-01T00:00:00Z',
      });

      expect(mapped['id'], 'org-1');
      expect(mapped['name'], 'Club A');
      expect(mapped['slug'], 'club-a');
      expect(mapped['legalName'], 'Club A SRL');
      expect(mapped['status'], 'active');
      expect(mapped['createdAt'], '2026-01-01T00:00:00Z');
      expect(mapped['logoUrl'], isNull);
      expect(mapped['timezone'], isNull);
    });
  });

  group('SupabaseRemoteStore.mapSettingsRow', () {
    test('mapea módulos y flags booleanos según la fila remota', () {
      final mapped = SupabaseRemoteStore.mapSettingsRow({
        'organization_id': 'org-1',
        'display_name': 'Club A',
        'modules': ['live_streaming', 'control_table'],
        'public_profile_enabled': true,
        'allow_public_live_streaming': false,
        'default_match_duration_minutes': 40,
        'updated_at': '2026-02-01T00:00:00Z',
      });

      expect(mapped['organizationId'], 'org-1');
      expect(mapped['displayName'], 'Club A');
      expect(mapped['modules'], isA<List<Object>>());
      expect(mapped['publicProfileEnabled'], isTrue);
      expect(mapped['allowPublicLiveStreaming'], isFalse);
      expect(mapped['defaultMatchDurationMinutes'], 40);
      expect(mapped['updatedAt'], '2026-02-01T00:00:00Z');
    });

    test('sin modules expone lista vacía y flags en false', () {
      final mapped = SupabaseRemoteStore.mapSettingsRow({
        'organization_id': 'org-2',
      });

      expect(mapped['modules'], const <Object>[]);
      expect(mapped['publicProfileEnabled'], isFalse);
      expect(mapped['allowPublicLiveStreaming'], isFalse);
    });
  });

  group('SupabaseRemoteStore.mapMembershipRow -> OrganizationMembership', () {
    test('mapea fila snake_case con role_codes y status', () {
      final mapped = SupabaseRemoteStore.mapMembershipRow({
        'id': 'm-1',
        'user_id': 'user-1',
        'organization_id': 'org-1',
        'role_codes': ['organization_admin', 'club_admin'],
        'status': 'active',
        'joined_at': '2026-01-15T00:00:00Z',
        'created_at': '2026-01-10T00:00:00Z',
      });

      final membership = OrganizationMembership.fromJson(mapped);
      expect(membership.id, 'm-1');
      expect(membership.userId, 'user-1');
      expect(membership.organizationId, 'org-1');
      expect(membership.roleIds, {'organization_admin', 'club_admin'});
      expect(membership.status.name, 'active');
      expect(membership.joinedAt, DateTime.parse('2026-01-15T00:00:00Z'));
      expect(membership.isActive, isTrue);
    });

    test('status ausente deriva de is_active', () {
      final active = OrganizationMembership.fromJson(
        SupabaseRemoteStore.mapMembershipRow({
          'id': 'm-2',
          'user_id': 'user-1',
          'organization_id': 'org-1',
          'is_active': true,
        }),
      );
      expect(active.status.name, 'active');

      final disabled = OrganizationMembership.fromJson(
        SupabaseRemoteStore.mapMembershipRow({
          'id': 'm-3',
          'user_id': 'user-1',
          'organization_id': 'org-1',
          'is_active': false,
        }),
      );
      expect(disabled.status.name, 'disabled');
    });

    test('status desconocido se degrada a activo sin romper', () {
      final membership = OrganizationMembership.fromJson(
        SupabaseRemoteStore.mapMembershipRow({
          'id': 'm-4',
          'user_id': 'user-1',
          'organization_id': 'org-1',
          'status': 'alien_status',
        }),
      );
      expect(membership.status.name, 'active');
    });
  });
}
