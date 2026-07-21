import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:notes/src/app.dart';
import 'package:notes/src/features/notes/data/categories_repository.dart';
import 'package:notes/src/features/notes/data/notes_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final notesBox = await Hive.openBox('notes');
  final categoriesBox = await Hive.openBox('categories');

  // Inject the opened Hive boxes into the provider graph.
  runApp(
    ProviderScope(
      overrides: [
        notesBoxProvider.overrideWithValue(notesBox),
        categoriesBoxProvider.overrideWithValue(categoriesBox),
      ],
      child: const MyApp(),
    ),
  );
}
