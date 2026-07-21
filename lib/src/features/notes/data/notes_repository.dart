import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:notes/src/features/notes/domain/note_model.dart';

/// Data Layer — Notes repository.
///
/// The single source of truth for notes. Wraps the Hive box (the data
/// source) and converts the stored JSON maps (DTOs) into [NoteModel]s.
class NotesRepository {
  NotesRepository(this._box) {
    if (_box.isEmpty) {
      for (final note in _seed) {
        _box.put(note.id, note.toJson());
      }
    }
  }

  final Box _box;
  static final Uuid _uuid = Uuid();

  static final List<NoteModel> _seed = [
    NoteModel(
      id: '1',
      title: 'Созвон по релизу',
      content: 'Обсудить блокеры, финальный QA и дату публикации в сторах.',
      categoryId: 'work',
      createdAt: DateTime(2026, 7, 6),
    ),
    NoteModel(
      id: '2',
      title: 'Идея для приложения',
      content: 'Оффлайн-первый менеджер заметок с быстрым поиском и тегами.',
      categoryId: 'idea',
      createdAt: DateTime(2026, 7, 5),
    ),
    NoteModel(
      id: '3',
      title: 'Список покупок',
      content: 'Кофе, овсянка, оливковое масло, лимоны, зелёный чай.',
      categoryId: 'personal',
      createdAt: DateTime(2026, 7, 4),
    ),
    NoteModel(
      id: '4',
      title: 'Книги на лето',
      content: 'Дюна, Пределы роста, Проект «Аве Мария».',
      categoryId: 'personal',
      createdAt: DateTime(2026, 7, 2),
    ),
  ];

  Future<void> createNote(NoteModel note) async {
    final created = note.copyWith(id: _uuid.v4(), createdAt: DateTime.now());
    await _box.put(created.id, created.toJson());
  }

  Future<void> updateNote(NoteModel note) async {
    await _box.put(note.id, note.toJson());
  }

  Future<void> deleteNote(NoteModel note) async {
    await _box.delete(note.id);
  }

  Future<void> clearCategory(String categoryId) async {
    for (final key in _box.keys) {
      final note = _fromBoxValue(_box.get(key));
      if (note.categoryId == categoryId) {
        await _box.put(key, note.copyWith(categoryId: '').toJson());
      }
    }
  }

  Future<NoteModel> getNoteById(String id) async {
    return _fromBoxValue(_box.get(id));
  }

  Future<List<NoteModel>> getNotes() async {
    final notes = _box.values.map(_fromBoxValue).toList();
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  NoteModel _fromBoxValue(dynamic value) {
    return NoteModel.fromJson(Map<String, dynamic>.from(value as Map));
  }
}

/// Overridden in `main()` with the opened Hive box.
final notesBoxProvider = Provider<Box>((ref) {
  throw UnimplementedError('notesBoxProvider must be overridden in main()');
});

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository(ref.watch(notesBoxProvider));
});
