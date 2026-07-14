import '../models/category_model.dart';
import '../models/note_model.dart';

sealed class NotesEvent {
  const NotesEvent();
}

class NotesLoadRequested extends NotesEvent {
  const NotesLoadRequested();
}

class NotesCategoryFilterChanged extends NotesEvent {
  const NotesCategoryFilterChanged(this.categoryId);

  final String categoryId;
}

class NoteSaved extends NotesEvent {
  const NoteSaved(this.note, {required this.isEditing});

  final NoteModel note;
  final bool isEditing;
}

class NoteDeleted extends NotesEvent {
  const NoteDeleted(this.note);

  final NoteModel note;
}

class CategoryCreated extends NotesEvent {
  const CategoryCreated(this.name);

  final String name;
}

class CategoryRenamed extends NotesEvent {
  const CategoryRenamed(this.category);

  final CategoryModel category;
}

class CategoryDeleted extends NotesEvent {
  const CategoryDeleted(this.category);

  final CategoryModel category;
}
