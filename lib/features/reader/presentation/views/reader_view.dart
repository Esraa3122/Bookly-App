import 'package:bookly/core/widgets/book_state.dart';
import 'dart:async';
import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/brand.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../data/chapter.dart';
import 'widgets/reader_controls.dart';

class ReaderView extends StatefulWidget {
  const ReaderView({super.key, required this.book});
  final Classic book;
  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> with WidgetsBindingObserver {
  late final library = context.read<LibraryCubit>();
  late final initial = library.state.position(widget.book);
  late int chapter = initial.chapter;
  late double fraction = initial.fraction;
  late Future<List<Chapter>> chapters = Chapter.load(widget.book);
  final scroll = ScrollController(keepScrollOffset: false);
  Timer? pending;
  bool restoring = true;
  bool loaded = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (restoring || !scroll.hasClients) return;
    final extent = scroll.position.maxScrollExtent;
    fraction = extent <= 0 ? 0 : (scroll.offset / extent).clamp(0.0, 1.0);
    pending?.cancel();
    // Coalesce scroll events into one write and flush on exit or suspension.
    pending = Timer(const Duration(milliseconds: 300), _save);
  }

  void _save() {
    pending?.cancel();
    if (loaded) library.record(widget.book, Position(chapter, fraction));
  }

  // Wait for layout before converting the saved scroll fraction back to pixels.
  void _restore() {
    restoring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      scroll.jumpTo(scroll.position.maxScrollExtent * fraction);
      restoring = false;
      _save();
    });
  }

  void _move(int to) {
    if (to < 0 || to >= widget.book.chapters) return;
    pending?.cancel();
    setState(() {
      chapter = to;
      fraction = 0;
    });
    _restore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _save();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _save();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paper = context.select((LibraryCubit c) => c.state.paper);
    final size = context.select((LibraryCubit c) => c.state.size);
    final bg = paper ? const Color(0xfff7f0df) : kPrimaryColor;
    final fg = paper ? const Color(0xff352a24) : const Color(0xfff3e9df);
    final tint = paper ? const Color(0xff95431d) : accent;
    return BlocListener<LibraryCubit, LibraryState>(
      listenWhen: (a, b) => a.size != b.size,
      listener: (_, _) => _restore(),
      child: FutureBuilder<List<Chapter>>(
        future: chapters,
        builder: (context, snapshot) {
          final list = snapshot.data;
          if (list != null && !loaded) {
            loaded = true;
            _restore();
          }
          return Scaffold(
            backgroundColor: bg,
            appBar: AppBar(
              backgroundColor: bg,
              foregroundColor: fg,
              leading: const BackControl(),
              title: Text(
                widget.book.title,
                style: TextStyle(fontSize: 16, color: fg),
              ),
              actions: [
                IconButton(
                  tooltip: 'Contents',
                  icon: const Icon(Icons.toc_rounded),
                  onPressed: list == null
                      ? null
                      : () async {
                          final next = await showModalBottomSheet<int>(
                            context: context,
                            showDragHandle: true,
                            builder: (_) => ChapterPicker(list, chapter),
                          );
                          if (mounted && next != null) _move(next);
                        },
                ),
                IconButton(
                  tooltip: 'Reading settings',
                  icon: const Icon(Icons.text_fields),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => const TypeControls(),
                  ),
                ),
              ],
            ),
            body: snapshot.hasError
                ? Center(
                    child: SingleChildScrollView(
                      child: BookState(
                        art: Illustration.error,
                        title: 'Could not open this book',
                        message:
                            'Try loading this chapter again or go back to your shelf.',
                        action: FilledButton(
                          onPressed: () => setState(
                            () => chapters = Chapter.load(widget.book),
                          ),
                          child: const Text('Retry opening book'),
                        ),
                      ),
                    ),
                  )
                : list == null
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                    bottom: false,
                    child: Frame(
                      width: 760,
                      SingleChildScrollView(
                        controller: scroll,
                        padding: const EdgeInsets.fromLTRB(24, 18, 24, 44),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'SECTION ${chapter + 1} OF ${list.length}',
                              style: TextStyle(
                                color: tint,
                                letterSpacing: 1.7,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              list[chapter].title,
                              style: serif.copyWith(fontSize: 33, color: fg),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              list[chapter].text,
                              style: TextStyle(
                                fontFamily: kGtSectraFine,
                                fontSize: size,
                                height: 1.65,
                                color: fg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            bottomNavigationBar: list == null
                ? null
                : SafeArea(
                    top: false,
                    child: Frame(
                      width: 760,
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListenableBuilder(
                            listenable: scroll,
                            builder: (_, _) => LinearProgressIndicator(
                              value: (chapter + fraction) / list.length,
                              color: tint,
                              backgroundColor: fg.withValues(alpha: .10),
                              minHeight: 3,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  tooltip: 'Previous section',
                                  onPressed: chapter == 0
                                      ? null
                                      : () => _move(chapter - 1),
                                  icon: Icon(
                                    Icons.arrow_back,
                                    color: chapter == 0
                                        ? fg.withValues(alpha: .3)
                                        : fg,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    '${chapter + 1} / ${list.length}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: fg),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    if (chapter + 1 < list.length) {
                                      _move(chapter + 1);
                                      return;
                                    }
                                    restoring = true;
                                    fraction = 1;
                                    _save();
                                    context.go('/home');
                                  },
                                  child: Text(
                                    chapter + 1 == list.length
                                        ? 'Finish'
                                        : 'Next',
                                    style: TextStyle(color: tint),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
