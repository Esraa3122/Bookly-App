import 'package:bookly/core/widgets/book_state.dart';
import 'package:bookly/core/utils/open_books.dart';
import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/book_tile.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/home/domain/repos/home_repo.dart';
import 'package:bookly/features/home/domain/use_cases/search_books_use_case.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../manager/search_cubit.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SearchCubit(SearchBooksUseCase(context.read<HomeRepo>())),
    child: const _SearchBody(),
  );
}

class _SearchBody extends StatefulWidget {
  const _SearchBody();
  @override
  State<_SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends State<_SearchBody> {
  final input = TextEditingController();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    final s = context.watch<SearchCubit>().state;
    final books = s.query.isEmpty ? classics : s.books;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 18),
          child: Text('Search', style: serif),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: input,
            onChanged: (q) => cubit.update(q),
            onSubmitted: (q) => cubit.update(q, now: true),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Title, author or genre',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: panel,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(18),
              ),
              suffixIcon: s.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: () {
                        input.clear();
                        cubit.update('');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey(s.query),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20),
            children: [
              if (s.query.isEmpty)
                const Text(
                  'Available offline',
                  style: TextStyle(color: accent, fontSize: 16),
                ),
              if (s.busy)
                const LinearProgressIndicator(
                  semanticsLabel: 'Searching Google Books',
                ),
              if (s.failure != null)
                CatalogError(
                  s.failure!,
                  () => cubit.update(s.query, now: true),
                  extra: TextButton.icon(
                    onPressed: () => openBooks(context, query: s.query),
                    label: const Text('Search on Google Books'),
                    icon: const Icon(Icons.open_in_new, size: 16),
                  ),
                ),
              if (books.isEmpty && !s.busy && s.failure == null)
                BookState(
                  art: Illustration.search,
                  title: 'No matches yet',
                  message: s.query.length < 2
                      ? 'Enter at least two characters to search online.'
                      : 'Try another title, author or genre.',
                  action: TextButton(
                    onPressed: () {
                      input.clear();
                      cubit.update('');
                    },
                    child: const Text('Clear search'),
                  ),
                ),
              if (s.failure != null && books.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No offline matches.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mist),
                  ),
                ),
              for (final book in books) BookTile(book),
            ],
          ),
        ),
      ],
    );
  }
}
