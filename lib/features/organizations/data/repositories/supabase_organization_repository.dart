import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/organization.dart';
import '../../domain/repositories/organization_repository.dart';
import '../datasources/supabase/supabase_organization_datasource.dart';

/// Repositorio de organizaciones sobre Supabase (bootstrap remoto).
///
/// Delegado al datasource preparado mediante gateway. La lista global
/// ([getAll]) corresponde a las organizaciones del usuario autenticado: el
/// servidor solo expone aquellas con membresía activa (RLS V4/V5).
class SupabaseOrganizationRepository implements OrganizationRepository {
  SupabaseOrganizationRepository(
    this._datasource, {
    required SupabaseClient client,
  }) : _client = client;

  final SupabaseOrganizationDatasource _datasource;
  final SupabaseClient _client;

  String get _currentUserId => _client.auth.currentUser?.id ?? '';

  @override
  Future<List<Organization>> getAll() async {
    return _datasource.getForUser(_currentUserId);
  }

  @override
  Future<List<Organization>> getByUser(String userId) {
    return _datasource.getForUser(userId);
  }

  @override
  Future<Organization?> getById(String id) => _datasource.getById(id);

  @override
  Future<Organization?> getBySlug(String slug) => _datasource.getBySlug(slug);

  @override
  Future<bool> existsBySlug(String slug) async {
    return await _datasource.getBySlug(slug) != null;
  }

  @override
  Future<Organization> create(Organization organization) {
    return _datasource.create(organization);
  }

  @override
  Future<Organization> update(Organization organization) {
    return _datasource.update(organization);
  }
}
