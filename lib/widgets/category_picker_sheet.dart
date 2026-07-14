import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/notes_bloc.dart';
import '../models/category_model.dart';
import '../theme/app_colors.dart';
import 'category_picker_header.dart';
import 'category_picker_list.dart';
import 'confirm_dialog.dart';

class CategoryPickerSheet extends StatefulWidget {
  const CategoryPickerSheet({super.key, required this.selectedCategoryId});

  final String selectedCategoryId;

  static Future<String?> show(
    BuildContext context, {
    required String selectedCategoryId,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          CategoryPickerSheet(selectedCategoryId: selectedCategoryId),
    );
  }

  @override
  State<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<CategoryPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createCategory(String rawName) async {
    final name = rawName.trim();
    if (name.isEmpty) return;
    final bloc = context.read<NotesBloc>();
    bloc.add(CategoryCreated(name));
    final state = await bloc.stream.firstWhere(
      (s) => s.categories.any((c) => c.name == name),
    );
    if (!mounted) return;
    final created = state.categories.firstWhere((c) => c.name == name);
    Navigator.pop(context, created.id);
  }

  Future<void> _renameCategory(CategoryModel category) async {
    final bloc = context.read<NotesBloc>();
    final controller = TextEditingController(text: category.name);
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Переименовать категорию'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (newName != null && newName.isNotEmpty && newName != category.name) {
      bloc.add(CategoryRenamed(category.copyWith(name: newName)));
    }
  }

  Future<void> _deleteCategory(CategoryModel category) async {
    final bloc = context.read<NotesBloc>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Удалить категорию?',
      message: 'Заметки категории «${category.name}» останутся без категории.',
    );
    if (confirmed) bloc.add(CategoryDeleted(category));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<NotesBloc>().state;
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? state.categories
        : state.categories
              .where((c) => c.name.toLowerCase().contains(query))
              .toList();
    final exactMatch = state.categories.any(
      (c) => c.name.toLowerCase() == query,
    );
    final showCreate = query.isNotEmpty && !exactMatch;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.9,
      maxChildSize: 1,
      expand: false,
      builder: (context, scrollController) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                CategoryPickerHeader(
                  searchController: _searchController,
                  onSearchChanged: (value) => setState(() => _query = value),
                  onSearchSubmitted: (value) {
                    if (showCreate) _createCategory(value);
                  },
                ),
                Expanded(
                  child: CategoryPickerList(
                    scrollController: scrollController,
                    categories: filtered,
                    selectedCategoryId: widget.selectedCategoryId,
                    showCreate: showCreate,
                    createName: _searchController.text.trim(),
                    onCreate: () => _createCategory(_searchController.text),
                    onSelect: (category) => Navigator.pop(context, category.id),
                    onEdit: _renameCategory,
                    onDelete: _deleteCategory,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
