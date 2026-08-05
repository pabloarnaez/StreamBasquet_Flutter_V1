import '../../domain/entities/convocation.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../mock/mock_convocations.dart';

class ConvocationMemoryDataSource {
  final List<Convocation> _items = List.of(mockConvocations);

  Future<List<Convocation>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _items.where((c) => c.organizationId == organizationId),
    );
  }

  Future<Convocation?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final item =
        _items
            .where(
              (item) => item.organizationId == organizationId && item.id == id,
            )
            .firstOrNull;
    if (item == null && _items.any((candidate) => candidate.id == id)) {
      throw const CrossTenantAccessDenied();
    }
    return item;
  }

  Future<Convocation> create(
    String organizationId,
    Convocation convocation,
  ) async {
    _ensureTenant(organizationId, convocation);
    if (_items.any((item) => item.id == convocation.id)) {
      throw StateError('Ya existe una convocatoria con ese ID.');
    }
    final existing =
        _items
            .where(
              (item) =>
                  item.organizationId == organizationId &&
                  item.matchId == convocation.matchId &&
                  item.rosterId == convocation.rosterId,
            )
            .firstOrNull;
    if (existing != null) return existing;
    _items.add(convocation);
    return convocation;
  }

  Future<Convocation> update(
    String organizationId,
    Convocation convocation,
  ) async {
    _ensureTenant(organizationId, convocation);
    final index = _items.indexWhere(
      (item) =>
          item.organizationId == organizationId && item.id == convocation.id,
    );
    if (index == -1) throw StateError('Convocatoria no encontrada.');
    _items[index] = convocation;
    return convocation;
  }

  void _ensureTenant(String organizationId, Convocation entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
