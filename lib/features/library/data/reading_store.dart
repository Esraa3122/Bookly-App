import 'package:hive/hive.dart';
import 'package:bookly/features/home/domain/entities/book_entity.dart';

class ReadingStore {
  ReadingStore(this.saved, this.settings);
  final Box<BookEntity>? saved;
  final Box<dynamic>? settings;
  bool get durable => saved != null && settings != null;
  Future<void> change(BookEntity book, bool add) async {
    if (add) {
      // Persist the registered BookEntity type and restore classic metadata from its ID.
      await saved?.put(
        book.bookid,
        BookEntity(
          bookid: book.bookid,
          image: book.image,
          title: book.title,
          authorName: book.authorName,
          price: book.price,
          rating: book.rating,
        ),
      );
    } else {
      await saved?.delete(book.bookid);
    }
  }

  Future<void> set(String key, Object value) async => settings?.put(key, value);
}
