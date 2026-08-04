import '../../domain/entities/category.dart';
import '../mock/mock_categories.dart';

class CategoryMemoryDataSource {
  List<Category> _categories = [];

  CategoryMemoryDataSource() {
    _categories = List.from(mockCategories);
  }

  Future<List<Category>> getAll() async => List.unmodifiable(_categories);

  Future<List<Category>> getByOrganization(String organizationId) async {
    return List.unmodifiable(
      _categories.where((c) => c.organizationId == organizationId),
    );
  }

  Future<Category?> getById(String id) async {
    for (final cat in _categories) {
      if (cat.id == id) return cat;
    }
    return null;
  }

  Future<List<Category>> getByClubId(String clubId) async {
    final result = <Category>[];
    for (final cat in _categories) {
      if (cat.clubId == clubId) result.add(cat);
    }
    result.sort((a, b) {
      final aOrder = a.displayOrder ?? 999;
      final bOrder = b.displayOrder ?? 999;
      return aOrder.compareTo(bOrder);
    });
    return result;
  }

  Future<Category> create(Category category) async {
    _categories.add(category);
    return category;
  }

  Future<Category> update(Category category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
    }
    return category;
  }

  Future<void> delete(String id) async {
    _categories.removeWhere((c) => c.id == id);
  }
}
