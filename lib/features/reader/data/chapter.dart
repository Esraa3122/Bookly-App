import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';

class Chapter {
  const Chapter(this.title, this.text);
  final String title, text;
  static Future<List<Chapter>> load(Classic book) async {
    final data =
        jsonDecode(
              await rootBundle.loadString('assets/books/${book.number}.json'),
            )
            as List;
    if (data.length != book.chapters) {
      throw const FormatException('Unexpected chapter count');
    }
    return [
      for (final c in data) Chapter(c['title'] as String, c['text'] as String),
    ];
  }
}
