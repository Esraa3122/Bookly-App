import 'package:bookly/features/home/domain/entities/book_entity.dart';

abstract final class BookModel {
  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static BookEntity? fromJson(Object? row) {
    if (row is! Map || row['volumeInfo'] is! Map) return null;
    final info = row['volumeInfo'] as Map;
    final id = _text(row['id']);
    final title = _text(info['title']);
    // Reserve the classic- prefix for local books to avoid bookmark and route collisions.
    if (id == null ||
        title == null ||
        !RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(id) ||
        id.startsWith('classic-')) {
      return null;
    }
    final authors = info['authors'];
    final name = authors is List
        ? authors.map(_text).whereType<String>().join(', ')
        : '';
    final links = info['imageLinks'];
    final image = links is Map
        ? _text(links['thumbnail'] ?? links['smallThumbnail'])
        : null;
    final uri = Uri.tryParse(image ?? '');
    final rating = info['averageRating'];
    return BookEntity(
      bookid: id,
      title: title,
      authorName: name.isEmpty ? null : name,
      image:
          uri != null &&
              ['http', 'https'].contains(uri.scheme) &&
              uri.host.isNotEmpty
          ? uri.replace(scheme: 'https').toString()
          : null,
      rating: rating is num && rating >= 0 && rating <= 5 ? rating : null,
      price: null,
    );
  }
}
