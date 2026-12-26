import 'package:bookly/core/errors/failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repos/home_repo.dart';
import '../../domain/use_cases/fetch_featured_books_use_case.dart';
import '../../domain/use_cases/fetch_newest_books_use_case.dart';

class DiscoverState {
  const DiscoverState({
    this.books = const [],
    this.newest = false,
    this.loading = false,
    this.failure,
  });
  final List<BookEntity> books;
  final bool newest, loading;
  final Failure? failure;
  String? get error => failure?.message;
}

class DiscoverCubit extends Cubit<DiscoverState> {
  DiscoverCubit(this.repo) : super(const DiscoverState());
  final HomeRepo repo;
  int _generation = 0;
  Future<void> load({bool? newest}) async {
    // A slower response from the previous sort must not replace the current shelf.
    final ticket = ++_generation;
    final recent = newest ?? state.newest;
    final cache = repo.cached(recent);
    emit(DiscoverState(books: cache, newest: recent, loading: true));
    final result = await (recent
        ? FetchNewestBooksUseCase(repo)()
        : FetchFeaturedBooksUseCase(repo)());
    if (isClosed || ticket != _generation) return;
    emit(
      result.fold(
        (e) => DiscoverState(books: cache, newest: recent, failure: e),
        (books) => DiscoverState(books: books, newest: recent),
      ),
    );
  }
}
