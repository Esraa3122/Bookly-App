import 'package:bookly/core/widgets/book_state.dart';
import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/book_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../manager/discover_cubit.dart';

class OnlineShelf extends StatelessWidget {
  const OnlineShelf({super.key});
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DiscoverCubit>();
    return BlocBuilder<DiscoverCubit, DiscoverState>(
      builder: (context, s) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              const Text('Google Books', style: serif),
              PopupMenuButton<bool>(
                tooltip: 'Sort online books',
                initialValue: s.newest,
                onSelected: (value) => cubit.load(newest: value),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: false, child: Text('Featured')),
                  PopupMenuItem(value: true, child: Text('Newest')),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.newest ? 'Newest' : 'Featured',
                        style: const TextStyle(color: accent),
                      ),
                      const Icon(Icons.expand_more, color: accent, size: 19),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (s.loading)
            const LinearProgressIndicator(
              semanticsLabel: 'Loading Google Books',
            ),
          if (s.failure != null)
            CatalogError(
              s.failure!,
              () => cubit.load(),
              cached: s.books.isNotEmpty,
            ),
          if (!s.loading && s.failure == null && s.books.isEmpty)
            BookState(
              art: Illustration.search,
              compact: true,
              title: 'No books in this collection',
              message:
                  'Try another collection or choose one of the offline classics.',
              action: TextButton(
                onPressed: () => cubit.load(newest: !s.newest),
                child: Text(s.newest ? 'Show featured' : 'Show newest'),
              ),
            ),
          for (final book in s.books) BookTile(book),
        ],
      ),
    );
  }
}
