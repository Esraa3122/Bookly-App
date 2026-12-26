import 'dart:async';
import 'package:bookly/constants.dart';
import 'package:bookly/core/errors/failure.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

enum Illustration { shelf, search, error }

class BookState extends StatelessWidget {
  const BookState({
    required this.art,
    required this.title,
    required this.message,
    this.action,
    this.compact = false,
    super.key,
  });
  final Illustration art;
  final String title, message;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 102.0 : 210.0;
    final picture = ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * 2 / 3,
        // Bundle each illustration so the error view still works without a connection.
        child: Lottie.asset(
          'assets/animations/${art.name}.json',
          repeat: false,
          animate: !MediaQuery.disableAnimationsOf(context),
          errorBuilder: (_, _, _) => Icon(
            art == Illustration.error
                ? Icons.cloud_off_outlined
                : Icons.auto_stories_outlined,
            color: accent,
            size: 36,
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (_, box) {
        final row =
            compact &&
            box.maxWidth >= 330 &&
            MediaQuery.textScalerOf(context).scale(14) < 20;
        final text = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: row
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: row ? TextAlign.left : TextAlign.center,
              style: serif.copyWith(
                color: const Color(0xffffede6),
                fontSize: compact ? 21 : 26,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: row ? TextAlign.left : TextAlign.center,
              style: const TextStyle(color: mist, height: 1.4),
            ),
            if (action != null) ...[const SizedBox(height: 8), action!],
          ],
        );
        return Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: compact ? 760 : 480),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 18,
              vertical: compact ? 16 : 24,
            ),
            decoration: BoxDecoration(
              color: compact ? panel : kPrimaryColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: row
                ? Row(
                    children: [
                      picture,
                      const SizedBox(width: 14),
                      Expanded(child: text),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [picture, const SizedBox(height: 14), text],
                  ),
          ),
        );
      },
    );
  }
}

class CatalogError extends StatelessWidget {
  const CatalogError(
    this.failure,
    this.retry, {
    super.key,
    this.cached = false,
    this.extra,
  });
  final Failure failure;
  final VoidCallback retry;
  final bool cached;
  final Widget? extra;
  @override
  Widget build(BuildContext context) => BookState(
    art: Illustration.error,
    compact: true,
    title: failure.retryAt != null
        ? 'Online limit reached'
        : 'Catalog unavailable',
    message: cached
        ? 'Showing saved results. ${failure.message}'
        : failure.message,
    action: Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        RetryButton(until: failure.retryAt, onTap: retry),
        ?extra,
      ],
    ),
  );
}

class RetryButton extends StatefulWidget {
  const RetryButton({super.key, required this.until, required this.onTap});
  final DateTime? until;
  final VoidCallback onTap;
  @override
  State<RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<RetryButton> {
  Timer? timer;
  int get left =>
      ((widget.until?.difference(DateTime.now()).inMilliseconds ?? 0) / 1000)
          .ceil();
  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(RetryButton old) {
    super.didUpdateWidget(old);
    if (old.until != widget.until) _start();
  }

  void _start() {
    timer?.cancel();
    if (left > 0) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (left <= 0) t.cancel();
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = left;
    return TextButton.icon(
      style: TextButton.styleFrom(disabledForegroundColor: mist),
      onPressed: s > 0 ? null : widget.onTap,
      icon: Icon(s > 0 ? Icons.schedule : Icons.refresh_rounded, size: 17),
      label: Text(
        s <= 0
            ? 'Retry'
            : s < 60
            ? 'Retry in ${s}s'
            : 'Retry in ${(s / 60).ceil()} min',
      ),
    );
  }
}
