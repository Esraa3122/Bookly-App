import 'package:bookly/constants.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ReadingSpotlight extends StatelessWidget {
  const ReadingSpotlight({super.key});
  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryCubit>().state;
    final book = library.last ?? classics.first;
    final at = library.position(book);
    final started = library.last != null;
    final complete = at.progress(book) >= 1;
    return LayoutBuilder(
      builder: (_, box) {
        final large = box.maxWidth > 650;
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  book.image!,
                  fit: BoxFit.cover,
                  alignment: const Alignment(.15, .36),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xff26192b),
                        Color(0xe527192b),
                        Color(0x00161020),
                      ],
                      stops: [0, .36, .88],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  large ? 32 : 18,
                  large ? 42 : 22,
                  18,
                  large ? 42 : 22,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: box.maxWidth * (large ? .46 : .60),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        started
                            ? (complete ? 'FINISHED' : 'CONTINUE READING')
                            : 'EDITOR’S PICK',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.4,
                          color: accent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        book.title,
                        style: serif.copyWith(fontSize: large ? 39 : 28),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        book.authorName!,
                        style: const TextStyle(color: Color(0xffffe5d5)),
                      ),
                      if (started) ...[
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: at.progress(book),
                          backgroundColor: Colors.white24,
                          semanticsLabel: 'Reading progress',
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${(at.progress(book) * 100).round()}% read',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () {
                          if (complete) {
                            context.read<LibraryCubit>().record(
                              book,
                              const Position(0, 0),
                            );
                          }
                          context.push('/read/${book.bookid}');
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(40, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 19),
                        ),
                        child: Text(
                          complete
                              ? 'Read again'
                              : started
                              ? 'Resume'
                              : 'Read now',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
