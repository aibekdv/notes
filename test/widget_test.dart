// Widget test for the Riverpod migration: repository providers ->
// NotesController (Notifier) -> UI, plus a create-note mutation flowing back
// to the list.
//
// The presentation layer is exercised through in-memory fake repositories.
// The real Hive repositories perform disk I/O, which does not complete inside
// the widget-test fake-async zone (a fire-and-forget box.put() there leaves a
// pending write that hangs the test). Hive persistence is covered separately
// by plain async tests; here we only care about the Riverpod + UI wiring.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import 'package:notes/src/app.dart';
import 'package:notes/src/features/notes/data/categories_repository.dart';
import 'package:notes/src/features/notes/data/notes_repository.dart';
import 'package:notes/src/features/notes/domain/category_model.dart';
import 'package:notes/src/features/notes/domain/note_model.dart';

class _FakeNotesRepository implements NotesRepository {
  _FakeNotesRepository() {
    for (final note in [
      NoteModel(
        id: '1',
        title: 'Созвон по релизу',
        content: 'Обсудить блокеры и дату публикации.',
        categoryId: 'work',
        createdAt: DateTime(2026, 7, 6),
      ),
      NoteModel(
        id: '3',
        title: 'Список покупок',
        content: 'Кофе, овсянка, лимоны.',
        categoryId: 'personal',
        createdAt: DateTime(2026, 7, 4),
      ),
    ]) {
      _store[note.id] = note;
    }
  }

  final Map<String, NoteModel> _store = {};
  final Uuid _uuid = const Uuid();

  @override
  Future<void> createNote(NoteModel note) async {
    final created = note.copyWith(id: _uuid.v4(), createdAt: DateTime.now());
    _store[created.id] = created;
  }

  @override
  Future<void> updateNote(NoteModel note) async => _store[note.id] = note;

  @override
  Future<void> deleteNote(NoteModel note) async => _store.remove(note.id);

  @override
  Future<void> clearCategory(String categoryId) async {
    for (final entry in _store.entries.toList()) {
      if (entry.value.categoryId == categoryId) {
        _store[entry.key] = entry.value.copyWith(categoryId: '');
      }
    }
  }

  @override
  Future<NoteModel> getNoteById(String id) async => _store[id]!;

  @override
  Future<List<NoteModel>> getNotes() async {
    final notes = _store.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }
}

class _FakeCategoriesRepository implements CategoriesRepository {
  _FakeCategoriesRepository() {
    for (final category in const [
      CategoryModel(id: 'work', name: 'Работа'),
      CategoryModel(id: 'idea', name: 'Идеи'),
      CategoryModel(id: 'personal', name: 'Личное'),
    ]) {
      _store[category.id] = category;
    }
  }

  final Map<String, CategoryModel> _store = {};
  final Uuid _uuid = const Uuid();

  @override
  Future<CategoryModel> createCategory(String name) async {
    final category = CategoryModel(id: _uuid.v4(), name: name);
    _store[category.id] = category;
    return category;
  }

  @override
  Future<void> updateCategory(CategoryModel category) async =>
      _store[category.id] = category;

  @override
  Future<void> deleteCategory(CategoryModel category) async =>
      _store.remove(category.id);

  @override
  Future<List<CategoryModel>> getCategories() async {
    final categories = _store.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return categories;
  }
}

void main() {
  setUpAll(() {
    // buildAppTheme() uses GoogleFonts.manropeTextTheme(), which fetches the
    // font over the network at runtime. Fall back to a bundled font in tests
    // instead of making a real HTTP request.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  // NotesPage shows a CircularProgressIndicator while the controller loads.
  // That is an indefinite animation, so pumpAndSettle() would never settle;
  // advance a fixed number of frames instead — enough to cover route
  // transitions and the async (in-memory) load.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notesRepositoryProvider.overrideWithValue(_FakeNotesRepository()),
          categoriesRepositoryProvider.overrideWithValue(
            _FakeCategoriesRepository(),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await settle(tester);
  }

  testWidgets('renders seeded notes from the repository', (tester) async {
    await pumpApp(tester);

    expect(find.text('Заметки'), findsOneWidget);
    expect(find.text('Созвон по релизу'), findsOneWidget);
    expect(find.text('Список покупок'), findsOneWidget);
  });

  testWidgets('creates a note and shows it in the list', (tester) async {
    await pumpApp(tester);

    // Open the create page via the FAB.
    await tester.tap(find.byIcon(Icons.add));
    await settle(tester);

    // Enter a title (first TextField) and save (check button).
    await tester.enterText(find.byType(TextField).first, 'Купить билеты');
    await tester.tap(find.byIcon(Icons.check));
    await settle(tester);

    // The mutation went through the controller and the list refetched.
    expect(find.text('Купить билеты'), findsOneWidget);
  });
}
