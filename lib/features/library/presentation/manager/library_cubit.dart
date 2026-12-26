import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bookly/features/home/domain/entities/book_entity.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import '../../data/reading_store.dart';

class Position {
  const Position(this.chapter, this.fraction);
  final int chapter;
  final double fraction;
  // Give each section equal weight so page size and font changes do not alter the total.
  double progress(Classic book) => (chapter + fraction) / book.chapters;
  Map<String, Object> toMap() => {'chapter': chapter, 'fraction': fraction};
  static Position read(Classic book, Object? value) {
    if (value is! Map) return const Position(0, 0);
    final c = value['chapter'], f = value['fraction'];
    return Position(
      c is int ? c.clamp(0, book.chapters - 1) : 0,
      f is num && f.isFinite ? f.toDouble().clamp(0, 1) : 0,
    );
  }
}

class LibraryState {
  const LibraryState({
    this.saved = const {},
    this.positions = const {},
    this.lastId,
    this.size = 19,
    this.paper = false,
    this.warn = false,
  });
  final Map<String, BookEntity> saved;
  final Map<String, Position> positions;
  final String? lastId;
  final double size;
  final bool paper, warn;
  Classic? get last => classicFor(lastId ?? '');
  Position position(Classic book) =>
      positions[book.bookid] ?? const Position(0, 0);
  LibraryState copy({
    Map<String, BookEntity>? saved,
    Map<String, Position>? positions,
    String? lastId,
    double? size,
    bool? paper,
    bool? warn,
  }) => LibraryState(
    saved: saved ?? this.saved,
    positions: positions ?? this.positions,
    lastId: lastId ?? this.lastId,
    size: size ?? this.size,
    paper: paper ?? this.paper,
    warn: warn ?? this.warn,
  );
}

class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this.store) : super(_restore(store));
  final ReadingStore store;
  static LibraryState _restore(ReadingStore store) {
    final prefs = store.settings;
    final last = prefs?.get('last');
    final size = prefs?.get('size');
    final positions = <String, Position>{};
    for (final book in classics) {
      final value = prefs?.get(book.bookid);
      if (value != null) positions[book.bookid] = Position.read(book, value);
    }
    return LibraryState(
      saved: {
        for (final b in store.saved?.values ?? <BookEntity>[])
          b.bookid: classicFor(b.bookid) ?? b,
      },
      positions: positions,
      lastId: last is String ? last : null,
      size: size is num ? size.toDouble().clamp(15, 29) : 19,
      paper: prefs?.get('paper') == true,
      warn: !store.durable,
    );
  }

  Future<void> _persist(Future<void> operation) async {
    try {
      await operation;
    } catch (_) {
      if (!isClosed) emit(state.copy(warn: true));
    }
  }

  bool toggle(BookEntity book) {
    final saved = Map.of(state.saved);
    final add = !saved.containsKey(book.bookid);
    if (add) {
      saved[book.bookid] = book;
    } else {
      saved.remove(book.bookid);
    }
    emit(state.copy(saved: Map.unmodifiable(saved)));
    _persist(store.change(book, add));
    return add;
  }

  void record(Classic book, Position at) {
    if (isClosed) return;
    final previous = state.positions[book.bookid];
    if (state.lastId == book.bookid &&
        previous?.chapter == at.chapter &&
        previous?.fraction == at.fraction) {
      return;
    }
    final changed = state.lastId != book.bookid;
    emit(
      state.copy(
        positions: Map.unmodifiable({...state.positions, book.bookid: at}),
        lastId: book.bookid,
      ),
    );
    _persist(store.set(book.bookid, at.toMap()));
    if (changed) _persist(store.set('last', book.bookid));
  }

  void font(double value) {
    final size = value.clamp(15.0, 29.0);
    emit(state.copy(size: size));
    _persist(store.set('size', size));
  }

  void paper() {
    emit(state.copy(paper: !state.paper));
    _persist(store.set('paper', state.paper));
  }

  bool get welcomed => store.settings?.get('welcomed') == true;
  Future<void> finishTour() => _persist(store.set('welcomed', true));
}
