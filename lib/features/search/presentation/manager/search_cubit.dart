import 'package:bookly/core/errors/failure.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bookly/features/home/domain/entities/book_entity.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/home/domain/use_cases/search_books_use_case.dart';

class SearchState {
  const SearchState({
    this.query = '',
    this.books = const [],
    this.busy = false,
    this.failure,
  });
  final String query;
  final List<BookEntity> books;
  final bool busy;
  final Failure? failure;
  String? get error => failure?.message;
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this.search) : super(const SearchState());
  final SearchBooksUseCase search;
  Timer? _delay;
  int _ticket = 0;
  void update(String text, {bool now = false}) {
    final ticket = ++_ticket;
    _delay?.cancel();
    final q = text.trim();
    if (q.isEmpty) {
      emit(const SearchState());
      return;
    }
    String normalize(String value) => value.replaceAll('’', "'").toLowerCase();
    // Show local results immediately and debounce only the remote search.
    final matches = classics
        .where(
          (b) => normalize(
            '${b.title} ${b.authorName} ${b.genre}',
          ).contains(normalize(q)),
        )
        .toList();
    emit(SearchState(query: q, books: matches, busy: q.length > 1));
    if (q.length < 2) return;
    _delay = Timer(
      now ? Duration.zero : const Duration(milliseconds: 520),
      () async {
        final result = await search(q);
        // Discard stale results even if the user cleared the query during a request.
        if (isClosed || ticket != _ticket) return;
        emit(
          result.fold(
            (e) => SearchState(query: q, books: matches, failure: e),
            (items) => SearchState(query: q, books: [...matches, ...items]),
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _delay?.cancel();
    return super.close();
  }
}
