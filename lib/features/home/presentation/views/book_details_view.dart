import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/book_cover.dart';
import 'package:bookly/core/widgets/book_tile.dart';
import 'package:bookly/core/widgets/brand.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:bookly/core/utils/open_books.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/entities/classics.dart';

class BookDetailsView extends StatelessWidget {
  const BookDetailsView({super.key, required this.book});
  final BookEntity book;

  @override
  Widget build(BuildContext context) {
    final classic = classicFor(book.bookid);
    final library = context.watch<LibraryCubit>().state;
    final progress = library.positions[book.bookid];
    final done =
        classic != null && progress != null && progress.progress(classic) >= 1;
    return Scaffold(
      appBar: AppBar(
        leading: const BackControl(),
        title: const Text('Book details'),
        centerTitle: true,
        actions: [SaveButton(book), const SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: Frame(
          width: 680,
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            children: [
              Center(child: SizedBox(width: 164, child: BookCover(book))),
              const SizedBox(height: 22),
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: serif.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 7),
              Text(
                book.authorName ?? 'Unknown author',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, color: mist),
              ),
              const SizedBox(height: 12),
              if (classic != null)
                Text(
                  '${classic.genre}   ·   ${classic.year}   ·   ${classic.chapters} sections',
                  style: const TextStyle(color: accent),
                  textAlign: TextAlign.center,
                )
              else if (book.rating != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star_rounded, color: accent, size: 19),
                    Text(' ${book.rating} / 5'),
                  ],
                ),
              const SizedBox(height: 22),
              FilledButton.icon(
                icon: Icon(
                  classic == null ? Icons.open_in_new : Icons.menu_book_rounded,
                ),
                onPressed: () {
                  // Only bundled titles have chapter text available to the in-app reader.
                  if (classic == null) {
                    openBooks(context, id: book.bookid);
                    return;
                  }
                  if (done) {
                    context.read<LibraryCubit>().record(
                      classic,
                      const Position(0, 0),
                    );
                  }
                  context.push('/read/${classic.bookid}');
                },
                label: Text(
                  classic == null
                      ? 'Open Google Books'
                      : done
                      ? 'Read again'
                      : progress == null
                      ? 'Read offline'
                      : 'Continue reading',
                ),
              ),
              const SizedBox(height: 22),
              Text(
                classic?.blurb ??
                    'This title opens on Google Books. Availability and preview length depend on the publisher and your location.',
                style: const TextStyle(color: mist, height: 1.55, fontSize: 16),
              ),
              const SizedBox(height: 24),
              const Text('More to explore', style: serif),
              const SizedBox(height: 6),
              for (final other
                  in classics.where((b) => b.bookid != book.bookid).take(3))
                BookTile(other),
            ],
          ),
        ),
      ),
    );
  }
}
