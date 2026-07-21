import 'package:flutter/material.dart';

import 'package:notes/src/features/notes/domain/note_model.dart';
import 'create_note_page.dart';

class NoteDetailPage extends StatelessWidget {
  const NoteDetailPage({super.key, required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context) => CreateNotePage(note: note);
}
