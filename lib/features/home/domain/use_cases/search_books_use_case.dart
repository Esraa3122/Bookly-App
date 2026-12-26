import 'package:bookly/core/errors/failure.dart';
import 'package:bookly/core/use_cases/use_case.dart';
import 'package:dartz/dartz.dart';
import '../entities/book_entity.dart';
import '../repos/home_repo.dart';

class SearchBooksUseCase implements UseCase<List<BookEntity>, String> {
  SearchBooksUseCase(this.repo);
  final HomeRepo repo;
  @override
  Future<Either<Failure, List<BookEntity>>> call(String param) =>
      repo.search(param);
}
