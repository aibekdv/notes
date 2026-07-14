import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/notes_bloc.dart';
import '../../models/category_model.dart';
import '../../models/note_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category_field.dart';
import '../../widgets/category_picker_sheet.dart';
import '../../widgets/circle_icon_button.dart';
import '../../widgets/confirm_dialog.dart';

class CreateNotePage extends StatefulWidget {
  const CreateNotePage({super.key, this.note});

  final NoteModel? note;

  @override
  State<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends State<CreateNotePage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  late String _categoryId;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.note?.title ?? '';
    _contentController.text = widget.note?.content ?? '';
    final categories = context.read<NotesBloc>().state.categories;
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
    context.read<NotesBloc>().add(NoteSaved(note, isEditing: _isEditing));
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final note = widget.note;
    if (note == null) return;
    final bloc = context.read<NotesBloc>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Удалить заметку?',
      message: 'Действие нельзя отменить. Заметка будет удалена навсегда.',
    );
    if (!confirmed) return;
    bloc.add(NoteDeleted(note));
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
    final categories = context.watch<NotesBloc>().state.categories;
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
