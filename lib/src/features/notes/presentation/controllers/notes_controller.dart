import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:notes/src/features/notes/data/categories_repository.dart';
import 'package:notes/src/features/notes/data/notes_repository.dart';
import 'package:notes/src/features/notes/domain/category_model.dart';
import 'package:notes/src/features/notes/domain/note_model.dart';
import 'package:notes/src/features/notes/presentation/controllers/notes_state.dart';

/// Presentation Layer — Controller.
///
/// A Riverpod [Notifier] that replaces the previous BLoC. It loads notes
/// and categories from the repositories, holds the selected-category
/// filter, and re-fetches after every mutation. The UI watches its
/// [NotesState].
class NotesController extends Notifier<NotesState> {
  NotesRepository get _notes => ref.read(notesRepositoryProvider);
  CategoriesRepository get _categories => ref.read(categoriesRepositoryProvider);

  @override
  NotesState build() {
    // Defer the load until after build() returns — the notifier's state
    // cannot be written to while it is still initializing.
    Future.microtask(_load);
    return const NotesState();
  }

  Future<void> _load() async {
    final notes = await _notes.getNotes();
    final categories = await _categories.getCategories();
    state = state.copyWith(
      notes: notes,
      categories: categories,
      loading: false,
    );
  }

  void setCategoryFilter(String categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
  }

  Future<void> saveNote(NoteModel note, {required bool isEditing}) async {
    if (isEditing) {
      await _notes.updateNote(note);
    } else {
      await _notes.createNote(note);
    }
    await _load();
  }

  Future<void> deleteNote(NoteModel note) async {
    await _notes.deleteNote(note);
    await _load();
  }

  /// Returns the created category so callers can select it immediately.
  Future<CategoryModel> createCategory(String name) async {
    final created = await _categories.createCategory(name);
    await _load();
    return created;
  }

  Future<void> renameCategory(CategoryModel category) async {
    await _categories.updateCategory(category);
    await _load();
  }

  Future<void> deleteCategory(CategoryModel category) async {
    final resetFilter = state.selectedCategoryId == category.id;
    await _notes.clearCategory(category.id);
    await _categories.deleteCategory(category);
    await _load();
    if (resetFilter) {
      state = state.copyWith(selectedCategoryId: 'all');
    }
  }
}

final notesControllerProvider = NotifierProvider<NotesController, NotesState>(
  NotesController.new,
);
