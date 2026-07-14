import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/category_service.dart';
import '../services/note_service.dart';
import 'notes_event.dart';
import 'notes_state.dart';

export 'notes_event.dart';
export 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  NotesBloc(this._noteService, this._categoryService)
    : super(const NotesState()) {
    on<NotesLoadRequested>(_onLoadRequested);
    on<NotesCategoryFilterChanged>(_onCategoryFilterChanged);
    on<NoteSaved>(_onNoteSaved);
    on<NoteDeleted>(_onNoteDeleted);
    on<CategoryCreated>(_onCategoryCreated);
    on<CategoryRenamed>(_onCategoryRenamed);
    on<CategoryDeleted>(_onCategoryDeleted);
    add(const NotesLoadRequested());
  }

  final NoteService _noteService;
  final CategoryService _categoryService;

  Future<void> _onLoadRequested(
    NotesLoadRequested event,
    Emitter<NotesState> emit,
  ) async {
    final notes = await _noteService.getNotes();
    final categories = await _categoryService.getCategories();
    emit(state.copyWith(notes: notes, categories: categories, loading: false));
  }

  void _onCategoryFilterChanged(
    NotesCategoryFilterChanged event,
    Emitter<NotesState> emit,
  ) {
    emit(state.copyWith(selectedCategoryId: event.categoryId));
  }

  Future<void> _onNoteSaved(NoteSaved event, Emitter<NotesState> emit) async {
    if (event.isEditing) {
      await _noteService.updateNote(event.note);
    } else {
      await _noteService.createNote(event.note);
    }
    await _onLoadRequested(const NotesLoadRequested(), emit);
  }

  Future<void> _onNoteDeleted(
    NoteDeleted event,
    Emitter<NotesState> emit,
  ) async {
    await _noteService.deleteNote(event.note);
    await _onLoadRequested(const NotesLoadRequested(), emit);
  }

  Future<void> _onCategoryCreated(
    CategoryCreated event,
    Emitter<NotesState> emit,
  ) async {
    await _categoryService.createCategory(event.name);
    await _onLoadRequested(const NotesLoadRequested(), emit);
  }

  Future<void> _onCategoryRenamed(
    CategoryRenamed event,
    Emitter<NotesState> emit,
  ) async {
    await _categoryService.updateCategory(event.category);
    await _onLoadRequested(const NotesLoadRequested(), emit);
  }

  Future<void> _onCategoryDeleted(
    CategoryDeleted event,
    Emitter<NotesState> emit,
  ) async {
    final resetFilter = state.selectedCategoryId == event.category.id;
    await _noteService.clearCategory(event.category.id);
    await _categoryService.deleteCategory(event.category);
    await _onLoadRequested(const NotesLoadRequested(), emit);
    if (resetFilter) emit(state.copyWith(selectedCategoryId: 'all'));
  }
}
