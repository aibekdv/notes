import 'package:flutter/material.dart';

import 'package:notes/src/features/notes/presentation/pages/notes_page.dart';
import 'package:notes/src/theme/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Заметки',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const NotesPage(),
    );
  }
}
