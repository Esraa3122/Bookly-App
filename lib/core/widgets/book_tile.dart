import 'package:bookly/core/widgets/feedback_bar.dart';
import 'package:bookly/constants.dart';
import 'package:bookly/features/home/domain/entities/book_entity.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'book_cover.dart';

void showBook(BuildContext context, BookEntity book) =>
    context.push('/book/${Uri.encodeComponent(book.bookid)}', extra: book);

class SaveButton extends StatelessWidget {
  const SaveButton(this.book, {super.key});
  final BookEntity book;
  @override
  Widget build(BuildContext context) {
    final saved = context.select(
      (LibraryCubit c) => c.state.saved.containsKey(book.bookid),
    );
    return IconButton(
      onPressed: () {
        final cubit = context.read<LibraryCubit>();
        final added = cubit.toggle(book);
        showFeedbackBar(
          context,
          added ? 'Saved to My library' : 'Removed from My library',
          added ? Icons.bookmark_added_rounded : Icons.bookmark_remove_outlined,
          undo: added
              ? null
              : () {
                  // A late Undo must not remove a book the reader has already saved again.
                  if (!cubit.isClosed &&
                      !cubit.state.saved.containsKey(book.bookid)) {
                    cubit.toggle(book);
                  }
                },
        );
      },
      icon: Semantics(
        label: saved ? 'Remove from library' : 'Save to library',
        child: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 190),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            saved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
            key: ValueKey(saved),
            color: saved ? accent : mist,
          ),
        ),
      ),
    );
  }
}

class BookTile extends StatelessWidget {
  const BookTile(this.book, {super.key});
  final BookEntity book;
  @override
  Widget build(BuildContext context) {
    final classic = classicFor(book.bookid);
    final progress = context.select(
      (LibraryCubit c) => classic == null
          ? null
          : c.state.positions[book.bookid]?.progress(classic),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: InkWell(
        onTap: () => showBook(context, book),
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            SizedBox(width: 66, child: BookCover(book)),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: serif.copyWith(fontSize: 21),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.authorName ?? 'Unknown author',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: mist),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    progress == null
                        ? classic?.genre ?? 'Google Books'
                        : '${(100 * progress).round()}% read',
                    style: const TextStyle(fontSize: 12, color: accent),
                  ),
                ],
              ),
            ),
            SaveButton(book),
          ],
        ),
      ),
    );
  }
}
