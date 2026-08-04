import '../../domain/entities/convocation.dart';
import '../mock/mock_convocations.dart';

class ConvocationMemoryDataSource {
  final List<Convocation> _items = List.of(mockConvocations);

  Future<List<Convocation>> getAll() async => List.unmodifiable(_items);

  Future<List<Convocation>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _items.where((c) => c.organizationId == organizationId),
    );
  }

  Future<Convocation?> getById(String id) async =>
      _items.where((item) => item.id == id).firstOrNull;

  Future<Convocation> create(Convocation convocation) async {
    if (_items.any((item) => item.id == convocation.id)) {
      throw StateError('Ya existe una convocatoria con ese ID.');
    }
    final existing =
        _items
            .where(
              (item) =>
                  item.matchId == convocation.matchId &&
                  item.rosterId == convocation.rosterId,
            )
            .firstOrNull;
    if (existing != null) return existing;
    _items.add(convocation);
    return convocation;
  }

  Future<Convocation> update(Convocation convocation) async {
    final index = _items.indexWhere((item) => item.id == convocation.id);
    if (index == -1) throw StateError('Convocatoria no encontrada.');
    _items[index] = convocation;
    return convocation;
  }
}
