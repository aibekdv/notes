import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:notes/src/features/notes/domain/category_model.dart';
import 'package:notes/src/features/notes/presentation/controllers/notes_controller.dart';
import 'package:notes/src/theme/app_colors.dart';
import 'category_picker_header.dart';
import 'category_picker_list.dart';
import 'confirm_dialog.dart';

class CategoryPickerSheet extends ConsumerStatefulWidget {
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
  ConsumerState<CategoryPickerSheet> createState() =>
      _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<CategoryPickerSheet> {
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
    final created = await ref
        .read(notesControllerProvider.notifier)
        .createCategory(name);
    if (!mounted) return;
    Navigator.pop(context, created.id);
  }

  Future<void> _renameCategory(CategoryModel category) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _RenameCategoryDialog(initialName: category.name),
    );
    if (newName != null && newName.isNotEmpty && newName != category.name) {
      ref
          .read(notesControllerProvider.notifier)
          .renameCategory(category.copyWith(name: newName));
    }
  }

  Future<void> _deleteCategory(CategoryModel category) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Удалить категорию?',
      message: 'Заметки категории «${category.name}» останутся без категории.',
    );
    if (confirmed) {
      ref.read(notesControllerProvider.notifier).deleteCategory(category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notesControllerProvider);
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

/// Rename dialog with its own [TextEditingController].
///
/// The controller is owned by this widget's [State] so it is disposed only
/// when the dialog route is fully removed (after the dismiss animation),
/// instead of synchronously after `showDialog` returns — which would throw
/// "A TextEditingController was used after being disposed" while the outgoing
/// dialog is still being rebuilt during its exit transition.
class _RenameCategoryDialog extends StatefulWidget {
  const _RenameCategoryDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameCategoryDialog> createState() => _RenameCategoryDialogState();
}

class _RenameCategoryDialogState extends State<_RenameCategoryDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Переименовать категорию'),
      content: TextField(controller: _controller, autofocus: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}
