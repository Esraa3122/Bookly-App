import 'package:dio/dio.dart';

class Failure implements Exception {
  const Failure(this.message, {this.retryAt});
  final String message;
  final DateTime? retryAt;

  factory Failure.network(Object error) {
    if (error is Failure) return error;
    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status == 429) {
        // The retry timer limits local requests. Only Google can restore the quota.
        final seconds = int.tryParse(
          error.response?.headers.value('retry-after') ?? '',
        );
        return Failure(
          'Google Books has reached its request limit. Offline reading still works.',
          retryAt: DateTime.now().add(
            Duration(
              seconds: seconds != null && seconds > 0
                  ? seconds.clamp(1, 86400)
                  : 60,
            ),
          ),
        );
      }
      if (status == 403) {
        return const Failure(
          'Google Books declined the request. Check the API key and its restrictions.',
        );
      }
    }
    if (error is FormatException) {
      return const Failure('The online catalog returned unreadable book data.');
    }
    return const Failure(
      'Could not reach Google Books. Check your connection and try again.',
    );
  }
}
