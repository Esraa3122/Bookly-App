import 'package:bookly/features/home/domain/entities/book_entity.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class BookCover extends StatelessWidget {
  const BookCover(this.book, {super.key});
  final BookEntity book;

  @override
  Widget build(BuildContext context) {
    final local = classicFor(book.bookid);
    final image = book.image;
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final corners = BorderRadius.horizontal(
            left: Radius.circular(w * .028),
            right: Radius.circular(w * .064),
          );
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corners,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x65000000),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: corners,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (local != null) ...[
                    Image.asset(
                      local.image!,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                    Positioned(
                      top: w * .115,
                      left: w * .065,
                      right: w * .055,
                      child: Column(
                        children: [
                          Text(
                            local.coverTitle,
                            textAlign: TextAlign.center,
                            textScaler: TextScaler.noScaling,
                            style: serif.copyWith(
                              fontSize: w * (local.number == '84' ? .14 : .158),
                              color: const Color(0xffffefd2),
                              height: 1,
                              letterSpacing: -w * .004,
                              shadows: const [
                                Shadow(color: Colors.black, blurRadius: 6),
                              ],
                            ),
                          ),
                          SizedBox(height: w * .046),
                          Text(
                            local.authorName!.toUpperCase(),
                            textAlign: TextAlign.center,
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontSize: w * .051,
                              letterSpacing: w * .006,
                              color: const Color(0xffffdfa4),
                              fontWeight: FontWeight.bold,
                              shadows: const [
                                Shadow(color: Colors.black, blurRadius: 7),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (image != null && image.startsWith('https://'))
                    CachedNetworkImage(
                      imageUrl: image,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const ColoredBox(
                        color: panel,
                        child: Center(
                          child: SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                      errorWidget: (_, _, _) => const _MissingCover(),
                    )
                  else
                    const _MissingCover(),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x60140B15),
                          Color(0x30FFFFFF),
                          Color(0x48140B15),
                          Colors.transparent,
                        ],
                        stops: [0, .019, .048, .091],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MissingCover extends StatelessWidget {
  const _MissingCover();
  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xff423456),
    child: Icon(Icons.menu_book_rounded, color: accent),
  );
}
