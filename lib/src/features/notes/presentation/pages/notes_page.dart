import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:notes/src/features/notes/presentation/controllers/notes_controller.dart';
import 'package:notes/src/theme/app_colors.dart';
import 'package:notes/src/utils/date_format.dart';
import 'package:notes/src/features/notes/presentation/widgets/circle_icon_button.dart';
import 'package:notes/src/features/notes/presentation/widgets/empty_notes.dart';
import 'package:notes/src/features/notes/presentation/widgets/note_widget.dart';
import 'package:notes/src/features/notes/presentation/widgets/tab_category.dart';
import 'create_note_page.dart';
import 'note_detail_page.dart';
import 'search_notes_page.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesControllerProvider);
    final controller = ref.read(notesControllerProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: state.loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : Column(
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
                              onTap: () => controller.setCategoryFilter('all'),
                            );
                          }
                          final category = state.categories[i - 1];
                          return TabCategory(
                            label: category.name,
                            selected: state.selectedCategoryId == category.id,
                            onTap: () =>
                                controller.setCategoryFilter(category.id),
                          );
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: state.filteredNotes.isEmpty
                        ? const Center(child: EmptyNotesWidget())
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 2, 20, 100),
                            itemCount: state.filteredNotes.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, i) {
                              final note = state.filteredNotes[i];
                              return NoteCardWidget(
                                note: note,
                                categoryName: state.categoryName(
                                  note.categoryId,
                                ),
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
