import 'package:flutter/material.dart';

import '../../models/note_model.dart';
import '../create/create_note_page.dart';

class NoteDetailPage extends StatelessWidget {
  const NoteDetailPage({super.key, required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context) => CreateNotePage(note: note);
}
