import 'package:flutter/gestures.dart';
import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/book_cover.dart';
import 'package:bookly/core/widgets/book_tile.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:flutter/material.dart';

class OfflineShelf extends StatelessWidget {
  const OfflineShelf({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text('Read offline', style: serif)),
          const Icon(Icons.offline_pin_outlined, color: accent, size: 16),
          const SizedBox(width: 5),
          const Text('6 books', style: TextStyle(color: mist)),
        ],
      ),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (_, box) {
          final width = ((box.maxWidth - 5 * 16) / 6).clamp(120.0, 164.0);
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          return SizedBox(
            height: width * 1.5 + 90 * scale,
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {
                  ...ScrollConfiguration.of(context).dragDevices,
                  PointerDeviceKind.mouse,
                },
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: classics.length,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (_, index) {
                  final book = classics[(index + 1) % classics.length];
                  return SizedBox(
                    width: width,
                    child: InkWell(
                      onTap: () => showBook(context, book),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BookCover(book),
                          const SizedBox(height: 10),
                          Text(
                            book.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            book.authorName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: mist),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    ],
  );
}
