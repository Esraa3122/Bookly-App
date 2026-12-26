import 'package:bookly/core/errors/failure.dart';
import 'package:dartz/dartz.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repos/home_repo.dart';
import '../data_sources/home_remote_data_source.dart';
import '../data_sources/home_local_data_source.dart';

class HomeRepoImpl implements HomeRepo {
  HomeRepoImpl(this.remote, this.local);
  final HomeRemoteDataSource remote;
  final HomeLocalDataSource local;

  Failure? _limit;
  final _pending =
      <(String, bool?), Future<Either<Failure, List<BookEntity>>>>{};

  @override
  List<BookEntity> cached(bool newest) => local.read(newest);
  @override
  Future<Either<Failure, List<BookEntity>>> fetchFeaturedBooks() =>
      _fetch('subject:fiction', recent: false);
  @override
  Future<Either<Failure, List<BookEntity>>> fetchNewestBooks() =>
      _fetch('subject:fiction', recent: true);
  @override
  Future<Either<Failure, List<BookEntity>>> search(String query) =>
      _fetch(query);
  Future<Either<Failure, List<BookEntity>>> _fetch(
    String query, {
    bool? recent,
  }) {
    // Search and both shelves share the same Google Books quota.
    final limit = _limit;
    if (limit != null && limit.retryAt!.isAfter(DateTime.now())) {
      return Future.value(left(limit));
    }
    // Only share requests with the same query and sort order while they are pending.
    final key = (query, recent);
    return _pending.putIfAbsent(
      key,
      () => _request(query, recent).whenComplete(() {
        _pending.remove(key);
      }),
    );
  }

  Future<Either<Failure, List<BookEntity>>> _request(
    String query,
    bool? recent,
  ) async {
    try {
      final items = await remote.load(query, newest: recent ?? false);
      if (recent != null) {
        try {
          await local.replace(recent, items);
        } catch (_) {
          /* Reading live results can continue if the cache is full. */
        }
      }
      return right(items);
    } catch (error) {
      final failure = Failure.network(error);
      if (failure.retryAt != null) _limit = failure;
      return left(failure);
    }
  }
}
