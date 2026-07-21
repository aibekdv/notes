import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:notes/src/features/notes/domain/note_model.dart';
import 'package:notes/src/features/notes/presentation/controllers/notes_controller.dart';
import 'package:notes/src/theme/app_colors.dart';
import 'package:notes/src/utils/date_format.dart';
import 'package:notes/src/features/notes/presentation/widgets/note_widget.dart';
import 'note_detail_page.dart';

class SearchNotesPage extends ConsumerStatefulWidget {
  const SearchNotesPage({super.key});

  @override
  ConsumerState<SearchNotesPage> createState() => _SearchNotesPageState();
}

class _SearchNotesPageState extends ConsumerState<SearchNotesPage> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notesControllerProvider);
    final query = _query.trim().toLowerCase();
    final results = query.isEmpty
        ? const <NoteModel>[]
        : state.notes
              .where(
                (n) =>
                    n.title.toLowerCase().contains(query) ||
                    n.content.toLowerCase().contains(query),
              )
              .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderStrong),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search,
                            size: 18,
                            color: AppColors.textFaint,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              autofocus: true,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Поиск заметок',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              onChanged: (value) =>
                                  setState(() => _query = value),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'Отмена',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (query.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 6, 26, 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _resultsLabel(results.length),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textFaint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: query.isEmpty
                  ? const Center(
                      child: Text(
                        'Введите запрос для поиска',
                        style: TextStyle(color: AppColors.textFaint),
                      ),
                    )
                  : results.isEmpty
                  ? const Center(
                      child: Text(
                        'Ничего не найдено',
                        style: TextStyle(color: AppColors.textFaint),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
                      itemCount: results.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final note = results[i];
                        return NoteCardWidget(
                          note: note,
                          categoryName: state.categoryName(note.categoryId),
                          dateLabel: formatRuDate(note.createdAt),
                          highlightQuery: query,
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
    );
  }

  String _resultsLabel(int n) {
    final mod100 = n % 100;
    final mod10 = n % 10;
    if (mod100 >= 11 && mod100 <= 14) return '$n результатов';
    if (mod10 == 1) return '$n результат';
    if (mod10 >= 2 && mod10 <= 4) return '$n результата';
    return '$n результатов';
  }
}
