import 'package:bookly/core/widgets/feedback_bar.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openBooks(
  BuildContext context, {
  String? id,
  String? query,
}) async {
  assert((id == null) != (query == null));
  final target = Uri.https(
    'books.google.com',
    '/books',
    id == null ? {'q': query!} : {'id': id},
  );
  try {
    if (await launchUrl(target, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // A missing browser and a rejected launch use the same recovery message.
  }
  if (context.mounted) {
    showFeedbackBar(
      context,
      'Could not open Google Books. Check your browser settings.',
      Icons.error_outline,
      error: true,
    );
  }
}
