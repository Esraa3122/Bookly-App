import 'package:bookly/features/home/domain/entities/book_entity.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/home/presentation/views/home_view.dart';
import 'package:bookly/features/home/presentation/views/book_details_view.dart';
import 'package:bookly/features/reader/presentation/views/reader_view.dart';
import 'package:bookly/features/splash/presentation/views/splash_view.dart';
import 'package:bookly/features/onboarding/presentation/views/onboarding_view.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRouter {
  static GoRouter create() => GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashView()),
      GoRoute(path: '/tour', builder: (_, _) => const OnboardingView()),
      GoRoute(path: '/home', builder: (_, _) => const HomeView()),
      GoRoute(
        path: '/book/:id',
        redirect: (_, s) =>
            s.extra is BookEntity || classicFor(s.pathParameters['id']!) != null
            ? null
            : '/home',
        builder: (_, s) => BookDetailsView(
          book: classicFor(s.pathParameters['id']!) ?? s.extra as BookEntity,
        ),
      ),
      GoRoute(
        path: '/read/:id',
        redirect: (_, s) =>
            classicFor(s.pathParameters['id']!) == null ? '/home' : null,
        builder: (_, s) =>
            ReaderView(book: classicFor(s.pathParameters['id']!)!),
      ),
    ],
  );
}
