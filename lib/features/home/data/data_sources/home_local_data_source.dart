import 'package:hive/hive.dart';
import '../../domain/entities/book_entity.dart';

class HomeLocalDataSource {
  HomeLocalDataSource(this.featured, this.newest);
  final Box<BookEntity>? featured, newest;
  Box<BookEntity>? _box(bool recent) => recent ? newest : featured;
  List<BookEntity> read(bool recent) => _box(recent)?.values.toList() ?? [];
  Future<void> replace(bool recent, List<BookEntity> books) async {
    final box = _box(recent);
    if (box == null || books.isEmpty) return;
    // Numeric keys preserve the server order even when an existing title changes rank.
    final entries = {
      for (var index = 0; index < books.length; index++) index: books[index],
    };
    await box.putAll(entries);
    await box.deleteAll(
      box.keys.where((key) => !entries.containsKey(key)).toList(),
    );
  }
}
