import 'package:bookly/core/utils/api_service.dart';
import '../../domain/entities/book_entity.dart';
import '../models/book_model/book_model.dart';

class HomeRemoteDataSource {
  HomeRemoteDataSource(this.api);
  final ApiService api;
  Future<List<BookEntity>> load(String query, {bool newest = false}) async {
    final response = await api.volumes(query, newest: newest);
    if (response['totalItems'] == 0) return [];
    final rows = response['items'];
    if (rows is! List) throw const FormatException('Missing books');
    final unique = <String, BookEntity>{};
    for (final item in rows) {
      final book = BookModel.fromJson(item);
      if (book != null) unique[book.bookid] = book;
    }
    if (rows.isNotEmpty && unique.isEmpty) {
      throw const FormatException('No valid books');
    }
    return unique.values.toList();
  }
}
