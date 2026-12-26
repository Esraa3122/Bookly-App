import 'package:bookly/constants.dart';
import 'package:flutter/material.dart';

void showFeedbackBar(
  BuildContext context,
  String message,
  IconData icon, {
  VoidCallback? undo,
  bool error = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  // Keep the visible message and Undo action tied to the latest bookmark change.
  messenger.removeCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      width: (MediaQuery.sizeOf(context).width - 32).clamp(180, 400).toDouble(),
      backgroundColor: const Color(0xff382d44),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xff56445f)),
      ),
      elevation: 5,
      duration: Duration(milliseconds: undo == null && !error ? 1500 : 3200),
      persist: false,
      content: Row(
        children: [
          Icon(icon, color: error ? const Color(0xffff978b) : accent, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
      action: undo == null
          ? null
          : SnackBarAction(label: 'Undo', textColor: accent, onPressed: undo),
    ),
  );
}
