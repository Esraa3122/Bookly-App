import 'package:bookly/core/widgets/book_state.dart';
import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/book_tile.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../manager/library_cubit.dart';

class LibraryView extends StatelessWidget {
  const LibraryView({super.key, required this.explore});
  final VoidCallback explore;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<LibraryCubit>().state;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        const Text('My library', style: serif),
        if (s.warn)
          const Text(
            'Device storage unavailable. Changes are temporary.',
            style: TextStyle(color: accent),
          ),
        if (s.positions.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Reading history',
            style: TextStyle(color: accent, fontSize: 17),
          ),
          for (final book in classics.where(
            (b) => s.positions.containsKey(b.bookid),
          ))
            BookTile(book),
        ],
        const SizedBox(height: 24),
        Text(
          'Saved books (${s.saved.length})',
          style: const TextStyle(color: accent, fontSize: 17),
        ),
        if (s.saved.isEmpty)
          BookState(
            art: Illustration.shelf,
            title: 'Your shelf is waiting',
            message: 'Tap the bookmark on a book to save it here.',
            action: FilledButton(
              onPressed: explore,
              child: const Text('Explore books'),
            ),
          ),
        for (final book in s.saved.values.toList().reversed) BookTile(book),
      ],
    );
  }
}
