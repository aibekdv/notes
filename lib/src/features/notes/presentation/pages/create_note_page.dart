import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:notes/src/features/notes/domain/category_model.dart';
import 'package:notes/src/features/notes/domain/note_model.dart';
import 'package:notes/src/features/notes/presentation/controllers/notes_controller.dart';
import 'package:notes/src/theme/app_colors.dart';
import 'package:notes/src/features/notes/presentation/widgets/category_field.dart';
import 'package:notes/src/features/notes/presentation/widgets/category_picker_sheet.dart';
import 'package:notes/src/features/notes/presentation/widgets/circle_icon_button.dart';
import 'package:notes/src/features/notes/presentation/widgets/confirm_dialog.dart';

class CreateNotePage extends ConsumerStatefulWidget {
  const CreateNotePage({super.key, this.note});

  final NoteModel? note;

  @override
  ConsumerState<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends ConsumerState<CreateNotePage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  late String _categoryId;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.note?.title ?? '';
    _contentController.text = widget.note?.content ?? '';
    final categories = ref.read(notesControllerProvider).categories;
    _categoryId =
        widget.note?.categoryId ??
        (categories.isNotEmpty ? categories.first.id : '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    final note =
        (widget.note ??
                NoteModel(
                  id: '',
                  title: '',
                  content: '',
                  categoryId: _categoryId,
                  createdAt: DateTime.now(),
                ))
            .copyWith(
              title: title,
              content: _contentController.text.trim(),
              categoryId: _categoryId,
            );
    ref
        .read(notesControllerProvider.notifier)
        .saveNote(note, isEditing: _isEditing);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final note = widget.note;
    if (note == null) return;
    final controller = ref.read(notesControllerProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Удалить заметку?',
      message: 'Действие нельзя отменить. Заметка будет удалена навсегда.',
    );
    if (!confirmed) return;
    controller.deleteNote(note);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickCategory() async {
    final selectedId = await CategoryPickerSheet.show(
      context,
      selectedCategoryId: _categoryId,
    );
    if (selectedId != null && mounted) {
      setState(() => _categoryId = selectedId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(notesControllerProvider).categories;
    final categoryName = categories
        .firstWhere(
          (c) => c.id == _categoryId,
          orElse: () => const CategoryModel(id: '', name: ''),
        )
        .name;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back,
                    onTap: () => Navigator.pop(context),
                  ),
                  Row(
                    children: [
                      if (_isEditing) ...[
                        CircleIconButton(
                          icon: Icons.delete_outline,
                          borderColor: AppColors.dangerBorder,
                          iconColor: AppColors.danger,
                          onTap: _delete,
                        ),
                        const SizedBox(width: 10),
                      ],
                      CircleIconButton(
                        icon: Icons.check,
                        filled: true,
                        background: AppColors.primary,
                        iconColor: Colors.white,
                        onTap: _save,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 4, 26, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _titleController,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Заголовок',
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CategoryField(
                      categoryName: categoryName,
                      onTap: _pickCategory,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _contentController,
                      maxLines: null,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.62,
                        color: AppColors.textBody,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Текст заметки…',
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
