import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'blocs/notes_bloc.dart';
import 'pages/notes_page.dart';
import 'services/category_service.dart';
import 'services/note_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final notesBox = await Hive.openBox('notes');
  final categoriesBox = await Hive.openBox('categories');
  runApp(MyApp(notesBox: notesBox, categoriesBox: categoriesBox));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.notesBox, required this.categoriesBox});

  final Box notesBox;
  final Box categoriesBox;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<NoteService>(create: (_) => NoteService(notesBox)),
        RepositoryProvider<CategoryService>(
          create: (_) => CategoryService(categoriesBox),
        ),
      ],
      child: BlocProvider(
        create: (context) => NotesBloc(
          context.read<NoteService>(),
          context.read<CategoryService>(),
        ),
        child: MaterialApp(
          title: 'Заметки',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: const NotesPage(),
        ),
      ),
    );
  }
}
