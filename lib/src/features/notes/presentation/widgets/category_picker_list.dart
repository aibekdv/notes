import 'package:flutter/material.dart';

import 'package:notes/src/features/notes/domain/category_model.dart';
import 'package:notes/src/theme/app_colors.dart';
import 'category_tile.dart';
import 'create_category_tile.dart';

class CategoryPickerList extends StatelessWidget {
  const CategoryPickerList({
    super.key,
    required this.scrollController,
    required this.categories,
    required this.selectedCategoryId,
    required this.showCreate,
    required this.createName,
    required this.onCreate,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final ScrollController scrollController;
  final List<CategoryModel> categories;
  final String selectedCategoryId;
  final bool showCreate;
  final String createName;
  final VoidCallback onCreate;
  final ValueChanged<CategoryModel> onSelect;
  final ValueChanged<CategoryModel> onEdit;
  final ValueChanged<CategoryModel> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      children: [
        if (showCreate) CreateCategoryTile(name: createName, onTap: onCreate),
        ...categories.map(
          (category) => CategoryTile(
            category: category,
            selected: category.id == selectedCategoryId,
            onSelect: () => onSelect(category),
            onEdit: () => onEdit(category),
            onDelete: () => onDelete(category),
          ),
        ),
        if (categories.isEmpty && !showCreate)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: Text(
                'Категории не найдены',
                style: TextStyle(color: AppColors.textFaint),
              ),
            ),
          ),
      ],
    );
  }
}
