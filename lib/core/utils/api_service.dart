import 'package:dio/dio.dart';

class ApiService {
  ApiService(this._dio);
  final Dio _dio;
  static const endpoint = 'https://www.googleapis.com/books/v1/volumes';
  Future<Map<String, dynamic>> volumes(
    String query, {
    bool newest = false,
  }) async {
    const key = String.fromEnvironment('GOOGLE_BOOKS_API_KEY');
    final result = await _dio.get<Map<String, dynamic>>(
      endpoint,
      queryParameters: {
        'q': query.trim(),
        'filter': 'free-ebooks',
        'printType': 'books',
        'maxResults': 16,
        'orderBy': newest ? 'newest' : 'relevance',
        if (key.isNotEmpty) 'key': key,
      },
    );
    return result.data ?? (throw const FormatException('Missing response'));
  }
}
