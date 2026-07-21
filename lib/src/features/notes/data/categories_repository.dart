import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:notes/src/features/notes/domain/category_model.dart';

/// Data Layer — Categories repository.
///
/// Wraps the Hive box for categories and converts the stored JSON maps
/// into [CategoryModel]s.
class CategoriesRepository {
  CategoriesRepository(this._box) {
    if (_box.isEmpty) {
      for (final category in _seed) {
        _box.put(category.id, category.toJson());
      }
    }
  }

  final Box _box;
  static final Uuid _uuid = Uuid();

  static const List<CategoryModel> _seed = [
    CategoryModel(id: 'work', name: 'Работа'),
    CategoryModel(id: 'idea', name: 'Идеи'),
    CategoryModel(id: 'personal', name: 'Личное'),
  ];

  Future<CategoryModel> createCategory(String name) async {
    final category = CategoryModel(id: _uuid.v4(), name: name);
    await _box.put(category.id, category.toJson());
    return category;
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _box.put(category.id, category.toJson());
  }

  Future<void> deleteCategory(CategoryModel category) async {
    await _box.delete(category.id);
  }

  Future<List<CategoryModel>> getCategories() async {
    final categories = _box.values
        .map(
          (value) =>
              CategoryModel.fromJson(Map<String, dynamic>.from(value as Map)),
        )
        .toList();
    categories.sort((a, b) => a.name.compareTo(b.name));
    return categories;
  }
}

/// Overridden in `main()` with the opened Hive box.
final categoriesBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('categoriesBoxProvider must be overridden in main()');
});

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  return CategoriesRepository(ref.watch(categoriesBoxProvider));
});
