import 'package:notes/src/features/notes/domain/category_model.dart';
import 'package:notes/src/features/notes/domain/note_model.dart';

class NotesState {
  const NotesState({
    this.notes = const [],
    this.categories = const [],
    this.selectedCategoryId = 'all',
    this.loading = true,
  });

  final List<NoteModel> notes;
  final List<CategoryModel> categories;
  final String selectedCategoryId;
  final bool loading;

  List<NoteModel> get filteredNotes {
    if (selectedCategoryId == 'all') return notes;
    return notes.where((n) => n.categoryId == selectedCategoryId).toList();
  }

  String categoryName(String categoryId) {
    return categories
        .firstWhere(
          (c) => c.id == categoryId,
          orElse: () => const CategoryModel(id: '', name: ''),
        )
        .name;
  }

  NotesState copyWith({
    List<NoteModel>? notes,
    List<CategoryModel>? categories,
    String? selectedCategoryId,
    bool? loading,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      loading: loading ?? this.loading,
    );
  }
}
