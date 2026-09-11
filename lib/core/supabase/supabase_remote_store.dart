import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/authorization/data/datasources/supabase/membership_remote_gateway.dart';
import '../../features/organizations/data/datasources/supabase/supabase_organization_datasource.dart';

/// Implementación concreta de los gateways remotos usando el cliente de
/// Supabase.
///
/// Confina el uso del SDK a `core/supabase`. Devuelve filas con claves
/// camelCase para que las entidades del dominio puedan mapearse vía
/// `fromJson`. Todas las lecturas se apoyan en RLS del lado servidor
/// (V4/V5): el cliente anónimo solo ve sus propias membresías y
/// organizaciones activas.
class SupabaseRemoteStore
    implements OrganizationRemoteGateway, MembershipRemoteGateway {
  SupabaseRemoteStore._(this._client);

  final SupabaseClient _client;

  static SupabaseRemoteStore? _instance;

  /// Instancia canónica configurada en el arranque.
  static SupabaseRemoteStore get instance {
    final store = _instance;
    if (store == null) {
      throw StateError('SupabaseRemoteStore no fue configurado.');
    }
    return store;
  }

  static bool get isConfigured => _instance != null;

  static void configure(SupabaseClient client) {
    _instance ??= SupabaseRemoteStore._(client);
  }

  // ── Organizations ────────────────────────────────────────────────

  @override
  Future<Map<String, dynamic>?> selectOrganizationById(String id) async {
    final row =
        await _client.from('organizations').select().eq('id', id).maybeSingle();
    return row == null ? null : mapOrganizationRow(row);
  }

  @override
  Future<Map<String, dynamic>?> selectOrganizationBySlug(String slug) async {
    final row =
        await _client
            .from('organizations')
            .select()
            .eq('slug', slug)
            .maybeSingle();
    return row == null ? null : mapOrganizationRow(row);
  }

  @override
  Future<List<Map<String, dynamic>>> selectOrganizationsForUser(
    String userId,
  ) async {
    final memberships = await _client
        .from('memberships')
        .select('organization_id')
        .eq('user_id', userId);
    final orgIds = <String>{
      for (final row in memberships)
        if (row['organization_id'] != null) row['organization_id'].toString(),
    };
    if (orgIds.isEmpty) return const [];
    final rows = await _client
        .from('organizations')
        .select()
        .inFilter('id', orgIds.toList(growable: false));
    return rows.map(mapOrganizationRow).toList(growable: false);
  }

  @override
  Future<Map<String, dynamic>> insertOrganization(
    Map<String, dynamic> values,
  ) async {
    final row =
        await _client
            .from('organizations')
            .insert(_organizationToRow(values))
            .select()
            .single();
    return mapOrganizationRow(row);
  }

  @override
  Future<Map<String, dynamic>> updateOrganization(
    Map<String, dynamic> values,
  ) async {
    final id = values['id']?.toString();
    final row =
        await _client
            .from('organizations')
            .update(_organizationToRow(values))
            .eq('id', id ?? '')
            .select()
            .single();
    return mapOrganizationRow(row);
  }

  // ── Organization settings ────────────────────────────────────────

  @override
  Future<Map<String, dynamic>?> selectSettings(String organizationId) async {
    final row =
        await _client
            .from('organization_settings')
            .select()
            .eq('organization_id', organizationId)
            .maybeSingle();
    return row == null ? null : mapSettingsRow(row);
  }

  @override
  Future<Map<String, dynamic>> upsertSettings(
    Map<String, dynamic> values,
  ) async {
    final row =
        await _client
            .from('organization_settings')
            .upsert(_settingsToRow(values), onConflict: 'organization_id')
            .select()
            .single();
    return mapSettingsRow(row);
  }

  // ── Memberships ──────────────────────────────────────────────────

  @override
  Future<List<Map<String, dynamic>>> selectByUser(String userId) {
    return _client
        .from('memberships')
        .select()
        .eq('user_id', userId)
        .then((rows) => rows.map(mapMembershipRow).toList(growable: false));
  }

  // ── Mappers (puros y testeables) ─────────────────────────────────

  static Map<String, dynamic> mapOrganizationRow(Map<String, dynamic> row) {
    return {
      'id': row['id']?.toString() ?? '',
      'name': row['name']?.toString() ?? '',
      'slug': row['slug']?.toString() ?? '',
      'legalName': row['legal_name']?.toString(),
      'description': row['description']?.toString(),
      'logoUrl': row['logo_url']?.toString(),
      'primaryColor': row['primary_color']?.toString(),
      'secondaryColor': row['secondary_color']?.toString(),
      'timezone': row['timezone']?.toString(),
      'locale': row['locale']?.toString(),
      'countryCode': row['country_code']?.toString(),
      'status': row['status']?.toString(),
      'subscriptionPlan': row['subscription_plan']?.toString(),
      'createdAt': row['created_at']?.toString(),
      'updatedAt': row['updated_at']?.toString(),
      'deletedAt': row['deleted_at']?.toString(),
    };
  }

  static Map<String, dynamic> mapSettingsRow(Map<String, dynamic> row) {
    final rawModules = row['modules'];
    return {
      'organizationId': row['organization_id']?.toString() ?? '',
      'displayName': row['display_name']?.toString(),
      'shortName': row['short_name']?.toString(),
      'logoUrl': row['logo_url']?.toString(),
      'faviconUrl': row['favicon_url']?.toString(),
      'primaryColor': row['primary_color']?.toString(),
      'secondaryColor': row['secondary_color']?.toString(),
      'timezone': row['timezone']?.toString(),
      'locale': row['locale']?.toString(),
      'modules': rawModules is List ? rawModules : const <Object>[],
      'publicProfileEnabled': row['public_profile_enabled'] == true,
      'allowPublicLiveStreaming': row['allow_public_live_streaming'] == true,
      'dateFormat': row['date_format']?.toString(),
      'timeFormat': row['time_format']?.toString(),
      'defaultMatchDurationMinutes': row['default_match_duration_minutes'],
      'defaultPeriodCount': row['default_period_count'],
      'createdAt': row['created_at']?.toString(),
      'updatedAt': row['updated_at']?.toString(),
    };
  }

  static Map<String, dynamic> mapMembershipRow(Map<String, dynamic> row) {
    final status =
        row['status']?.toString() ??
        (row['is_active'] == true ? 'active' : 'disabled');
    return {
      'id': row['id']?.toString() ?? '',
      'userId': row['user_id']?.toString() ?? '',
      'organizationId': row['organization_id']?.toString() ?? '',
      'roleIds': row['role_codes'] is List ? row['role_codes'] : const [],
      'status': status,
      'invitedAt': row['invited_at']?.toString(),
      'joinedAt': row['joined_at']?.toString(),
      'leftAt': row['left_at']?.toString(),
      'createdAt': row['created_at']?.toString(),
    };
  }

  static Map<String, dynamic> _organizationToRow(Map<String, dynamic> values) {
    return {
      'name': values['name'],
      'slug': values['slug'],
      'legal_name': values['legalName'],
      'description': values['description'],
      'logo_url': values['logoUrl'],
      'primary_color': values['primaryColor'],
      'secondary_color': values['secondaryColor'],
      'timezone': values['timezone'],
      'locale': values['locale'],
      'country_code': values['countryCode'],
      'status': values['status'],
      'subscription_plan': values['subscriptionPlan'],
    }..removeWhere((_, value) => value == null);
  }

  static Map<String, dynamic> _settingsToRow(Map<String, dynamic> values) {
    return {
      'organization_id': values['organizationId'],
      'setting_key': 'tenant',
      'setting_value': '{}',
      'display_name': values['displayName'],
      'short_name': values['shortName'],
      'logo_url': values['logoUrl'],
      'favicon_url': values['faviconUrl'],
      'primary_color': values['primaryColor'],
      'secondary_color': values['secondaryColor'],
      'timezone': values['timezone'],
      'locale': values['locale'],
      'modules': values['modules'],
      'public_profile_enabled': values['publicProfileEnabled'],
      'allow_public_live_streaming': values['allowPublicLiveStreaming'],
      'date_format': values['dateFormat'],
      'time_format': values['timeFormat'],
      'default_match_duration_minutes': values['defaultMatchDurationMinutes'],
      'default_period_count': values['defaultPeriodCount'],
      'updated_at': values['updatedAt'],
    }..removeWhere((_, value) => value == null);
  }
}
