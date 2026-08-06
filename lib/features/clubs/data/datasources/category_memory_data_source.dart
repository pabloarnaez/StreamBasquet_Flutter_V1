import '../../domain/entities/category.dart';
import '../../../../core/errors/tenant_exception.dart';
import '../mock/mock_categories.dart';

class CategoryMemoryDataSource {
  List<Category> _categories = [];

  CategoryMemoryDataSource() {
    _categories = List.from(mockCategories);
  }

  Future<List<Category>> getByOrganization(String organizationId) async {
    requireOrganizationId(organizationId);
    return List.unmodifiable(
      _categories.where((c) => c.organizationId == organizationId),
    );
  }

  Future<Category?> getById(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    for (final cat in _categories) {
      if (cat.id == id && cat.organizationId == organizationId) return cat;
    }
    if (_categories.any((cat) => cat.id == id))
      throw const CrossTenantAccessDenied();
    return null;
  }

  Future<List<Category>> getByClubId(
    String organizationId,
    String clubId,
  ) async {
    requireOrganizationId(organizationId);
    final result = <Category>[];
    for (final cat in _categories) {
      if (cat.organizationId == organizationId && cat.clubId == clubId)
        result.add(cat);
    }
    result.sort((a, b) {
      final aOrder = a.displayOrder ?? 999;
      final bOrder = b.displayOrder ?? 999;
      return aOrder.compareTo(bOrder);
    });
    return result;
  }

  Future<Category> create(String organizationId, Category category) async {
    _ensureTenant(organizationId, category);
    _categories.add(category);
    return category;
  }

  Future<Category> update(String organizationId, Category category) async {
    _ensureTenant(organizationId, category);
    final index = _categories.indexWhere(
      (c) => c.id == category.id && c.organizationId == organizationId,
    );
    if (index == -1) throw ResourceNotFoundInTenant('Category', category.id);
    _categories[index] = category;
    return category;
  }

  Future<void> delete(String organizationId, String id) async {
    requireOrganizationId(organizationId);
    final index = _categories.indexWhere(
      (c) => c.id == id && c.organizationId == organizationId,
    );
    if (index == -1) {
      if (_categories.any((c) => c.id == id))
        throw const CrossTenantAccessDenied();
      throw ResourceNotFoundInTenant('Category', id);
    }
    _categories.removeAt(index);
  }

  void _ensureTenant(String organizationId, Category entity) {
    requireOrganizationId(organizationId);
    if (entity.organizationId != organizationId) throw const TenantMismatch();
  }
}
