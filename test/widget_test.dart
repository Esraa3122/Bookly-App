import 'package:lottie/lottie.dart';
import 'package:bookly/core/widgets/book_state.dart';
import 'package:bookly/core/widgets/book_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import 'dart:io';
import 'package:bookly/core/utils/api_service.dart';
import 'package:bookly/features/home/data/data_sources/home_local_data_source.dart';
import 'package:bookly/features/home/data/data_sources/home_remote_data_source.dart';
import 'package:bookly/features/home/data/models/book_model/book_model.dart';
import 'package:bookly/features/home/data/repos/home_repo_impl.dart';
import 'package:bookly/features/home/domain/entities/book_entity.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/home/domain/use_cases/search_books_use_case.dart';
import 'package:bookly/features/home/presentation/manager/discover_cubit.dart';
import 'package:bookly/features/library/data/reading_store.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:bookly/features/reader/data/chapter.dart';
import 'package:bookly/features/search/presentation/manager/search_cubit.dart';
import 'package:bookly/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

HomeRepoImpl repo({
  HomeLocalDataSource? cache,
  InterceptorSendCallback? handler,
}) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest:
          handler ??
          (o, h) => h.resolve(
            Response(
              requestOptions: o,
              statusCode: 200,
              data: {'totalItems': 0},
            ),
          ),
    ),
  );
  return HomeRepoImpl(
    HomeRemoteDataSource(ApiService(dio)),
    cache ?? HomeLocalDataSource(null, null),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('bookly_test');
    Hive.init(dir.path);
    Hive.registerAdapter(BookEntityAdapter());
  });
  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });
  test('All offline sections are readable and have headings', () async {
    for (final b in classics) {
      final sections = await Chapter.load(b);
      expect(sections.length, b.chapters);
      for (final s in sections) {
        expect(s.title.trim(), isNotEmpty);
        expect(s.text.trim().length, greaterThan(30));
      }
    }
  });
  test('Reject broken rows and tolerate missing images and authors', () {
    expect(BookModel.fromJson(null), isNull);
    expect(
      BookModel.fromJson({
        'id': 'classic-11',
        'volumeInfo': {'title': 'X'},
      }),
      isNull,
    );
    final b = BookModel.fromJson({
      'id': 'abc',
      'volumeInfo': {'title': 'New', 'averageRating': 8},
    })!;
    expect(b.authorName, isNull);
    expect(b.rating, isNull);
    expect(b.image, isNull);
  });
  test('Request sorting, deduplication and secure thumbnails', () async {
    final books = repo(
      handler: (o, h) {
        expect(o.queryParameters['orderBy'], 'newest');
        expect(o.queryParameters['filter'], 'free-ebooks');
        const item = {
          'id': 'book1',
          'volumeInfo': {
            'title': 'Flutter',
            'imageLinks': {'thumbnail': 'http://books.google.com/test'},
          },
        };
        h.resolve(
          Response(
            requestOptions: o,
            statusCode: 200,
            data: {
              'items': [item, null, item],
            },
          ),
        );
      },
    );
    final result = await books.fetchNewestBooks();
    expect(
      result.getOrElse(() => []).single.image,
      'https://books.google.com/test',
    );
  });
  test(
    'Restore saved classic, reading progress, first launch and settings after closing Hive',
    () async {
      Future<LibraryCubit> open() async => LibraryCubit(
        ReadingStore(
          await Hive.openBox<BookEntity>('shelf'),
          await Hive.openBox('prefs'),
        ),
      );
      final a = await open();
      final b = classics.first;
      expect(a.welcomed, isFalse);
      expect(a.toggle(b), isTrue);
      a.record(b, const Position(5, .42));
      a.paper();
      a.font(22);
      await a.finishTour();
      await a.close();
      await Hive.close();
      final c = await open();
      expect(c.welcomed, isTrue);
      expect(c.state.saved[b.bookid], b);
      expect(c.state.size, 22);
      expect(c.state.paper, isTrue);
      expect(c.state.last, b);
      expect(c.state.position(b).chapter, 5);
      expect(c.state.position(b).fraction, .42);
      expect(c.toggle(b), isFalse);
      await c.close();
      await Hive.close();
      final d = await open();
      expect(d.state.saved, isEmpty);
      await d.close();
    },
  );
  test('Quota failure keeps cached books in server order', () async {
    final cache = HomeLocalDataSource(
      null,
      await Hive.openBox<BookEntity>('new'),
    );
    BookEntity make(String id) => BookModel.fromJson({
      'id': id,
      'volumeInfo': {'title': id},
    })!;
    await cache.replace(true, [make('a'), make('z'), make('d')]);
    await cache.replace(true, [make('z'), make('a')]);
    final discover = DiscoverCubit(
      repo(
        cache: cache,
        handler: (o, h) => h.reject(
          DioException.badResponse(
            statusCode: 429,
            requestOptions: o,
            response: Response(requestOptions: o, statusCode: 429),
          ),
        ),
      ),
    );
    await discover.load(newest: true);
    expect(discover.state.books.map((b) => b.title), ['z', 'a']);
    expect(discover.state.error, contains('limit'));
    await discover.close();
  });
  test(
    'Late results cannot overwrite a newer search or restore a cleared search',
    () async {
      final started = Completer<void>(), release = Completer<void>();
      final search = SearchCubit(
        SearchBooksUseCase(
          repo(
            handler: (o, h) async {
              if (o.queryParameters['q'] == 'austen') {
                started.complete();
                await release.future;
              }
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: 200,
                  data: {'totalItems': 0},
                ),
              );
            },
          ),
        ),
      );
      search.update('austen', now: true);
      await started.future;
      final ready = search.stream.firstWhere(
        (s) => !s.busy && s.query == 'alice',
      );
      search.update('alice', now: true);
      await ready;
      release.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(search.state.books.single.authorName, 'Lewis Carroll');
      search.update('test');
      search.update('');
      expect(search.state.books, isEmpty);
      await search.close();
    },
  );
  for (final size in [const Size(320, 568), const Size(1280, 720)]) {
    testWidgets('Splash, tour and skip on $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(
        BooklyApp(store: ReadingStore(null, null), repo: repo()),
      );
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(find.text('Find your next read'), findsOneWidget);
      await t.tap(find.text('Skip'));
      await t.pumpAndSettle();
      expect(find.text('Read now'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  test(
    'A 429 pauses all online tabs and collapses identical pending calls',
    () async {
      var calls = 0;
      final books = repo(
        handler: (o, h) {
          calls++;
          h.reject(
            DioException.badResponse(
              statusCode: 429,
              requestOptions: o,
              response: Response(
                requestOptions: o,
                statusCode: 429,
                headers: Headers.fromMap({
                  'retry-after': ['120'],
                }),
              ),
            ),
          );
        },
      );
      final first = books.fetchNewestBooks();
      final second = books.fetchNewestBooks();
      expect(identical(first, second), isTrue);
      await first;
      final next = await books.search('fiction');
      expect(next.isLeft(), isTrue);
      next.fold(
        (failure) => expect(
          failure.retryAt!.difference(DateTime.now()).inSeconds,
          greaterThan(110),
        ),
        (_) => fail('Expected a cooldown'),
      );
      expect(calls, 1);
    },
  );
  test('Each bundled illustration contains real animation layers', () async {
    for (final scene in Illustration.values) {
      final c = await AssetLottie(
        'assets/animations/${scene.name}.json',
      ).load();
      expect(c.layers.length, greaterThan(5));
      expect(c.duration.inMilliseconds, greaterThan(1000));
    }
  });
  testWidgets(
    'A rapid save and remove shows only the last message and undo restores the title',
    (t) async {
      final lib = LibraryCubit(ReadingStore(null, null));
      addTearDown(lib.close);
      await t.pumpWidget(
        BlocProvider.value(
          value: lib,
          child: MaterialApp(home: Scaffold(body: SaveButton(classics.first))),
        ),
      );
      await t.tap(find.byType(SaveButton));
      await t.pump(const Duration(milliseconds: 70));
      await t.tap(find.byType(SaveButton));
      await t.pumpAndSettle();
      expect(find.text('Saved to My library'), findsNothing);
      expect(find.text('Removed from My library'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(lib.state.saved.keys, contains(classics.first.bookid));
      expect(find.byType(SnackBar), findsNothing);
    },
  );
}
