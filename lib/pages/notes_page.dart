import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/notes_bloc.dart';
import '../theme/app_colors.dart';
import '../utils/date_format.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/empty_notes.dart';
import '../widgets/note_widget.dart';
import '../widgets/tab_category.dart';
import 'create/create_note_page.dart';
import 'detail/note_detail_page.dart';
import 'search/search_notes_page.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<NotesBloc, NotesState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            final notes = state.filteredNotes;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Заметки',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      CircleIconButton(
                        icon: Icons.search,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SearchNotesPage(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    left: 24,
                    right: 24,
                    bottom: 14,
                  ),
                  child: SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.categories.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(width: 9),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return TabCategory(
                            label: 'Все',
                            selected: state.selectedCategoryId == 'all',
                            onTap: () => context.read<NotesBloc>().add(
                              const NotesCategoryFilterChanged('all'),
                            ),
                          );
                        }
                        final category = state.categories[i - 1];
                        return TabCategory(
                          label: category.name,
                          selected: state.selectedCategoryId == category.id,
                          onTap: () => context.read<NotesBloc>().add(
                            NotesCategoryFilterChanged(category.id),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: notes.isEmpty
                      ? const Center(child: EmptyNotesWidget())
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 2, 20, 100),
                          itemCount: notes.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            final note = notes[i];
                            return NoteCardWidget(
                              note: note,
                              categoryName: state.categoryName(note.categoryId),
                              dateLabel: formatRuDate(note.createdAt),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NoteDetailPage(note: note),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateNotePage()),
        ),
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
