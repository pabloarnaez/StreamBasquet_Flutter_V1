import 'supabase_client.dart';
import '../errors/tenant_exception.dart';

/// Base helper for Supabase datasource implementations.
abstract class SupabaseDatasourceHelper<T> {
  SupabaseDatasourceHelper(this._tableName);

  final String _tableName;

  bool get _available => SupabaseClientProvider.isAvailable;

  String get tableName => _tableName;

  Future<List<T>> getAllByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    if (!_available) return [];
    return [];
  }

  Future<T?> getByTenantId(String organizationId, String id) async {
    if (organizationId.trim().isEmpty || id.trim().isEmpty) {
      throw ArgumentError('organizationId e id son obligatorios');
    }
    final rows = await query(
      organizationId: organizationId,
      column: 'id',
      value: id,
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<T> insert(String organizationId, T entity) async {
    requireOrganizationId(organizationId);
    if (!_available) return entity;
    return entity;
  }

  Future<T> update(String organizationId, String id, T entity) async {
    requireOrganizationId(organizationId);
    if (!_available) return entity;
    return entity;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    if (!_available) return;
  }

  Future<List<T>> query({
    required String organizationId,
    String? column,
    Object? value,
    String? orderColumn,
    bool ascending = true,
    int? limit,
  }) async {
    requireOrganizationId(organizationId);
    if (!_available) return [];
    return [];
  }
}
