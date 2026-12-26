import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:bookly/constants.dart';
import 'core/utils/app_router.dart';
import 'core/utils/functions/setup_service_locator.dart';
import 'features/home/domain/repos/home_repo.dart';
import 'features/library/data/reading_store.dart';
import 'features/library/presentation/manager/library_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Restore local state before the splash screen decides whether to show the tour.
  await setupServiceLocator();
  runApp(BooklyApp(store: getIt<ReadingStore>(), repo: getIt<HomeRepo>()));
}

class BooklyApp extends StatefulWidget {
  const BooklyApp({super.key, required this.store, required this.repo});
  final ReadingStore store;
  final HomeRepo repo;
  @override
  State<BooklyApp> createState() => _BooklyAppState();
}

class _BooklyAppState extends State<BooklyApp> {
  late final GoRouter router = AppRouter.create();
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: widget.repo,
      child: BlocProvider(
        create: (_) => LibraryCubit(widget.store),
        child: MaterialApp.router(
          title: 'Bookly',
          routerConfig: router,
          builder: (_, child) => Listener(
            onPointerDown: (_) => Tooltip.dismissAllToolTips(),
            child: child,
          ),
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            fontFamily: 'Roboto',
            colorScheme:
                ColorScheme.fromSeed(
                  seedColor: accent,
                  brightness: Brightness.dark,
                ).copyWith(
                  primary: accent,
                  onPrimary: kPrimaryColor,
                  surface: kPrimaryColor,
                ),
            scaffoldBackgroundColor: kPrimaryColor,
            tooltipTheme: TooltipThemeData(
              waitDuration: const Duration(milliseconds: 950),
              showDuration: const Duration(milliseconds: 1200),
              exitDuration: Duration.zero,
              decoration: BoxDecoration(
                color: const Color(0xff493852),
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: const TextStyle(color: Colors.white, fontSize: 13),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: kPrimaryColor,
              surfaceTintColor: Colors.transparent,
            ),
            bottomSheetTheme: const BottomSheetThemeData(
              backgroundColor: panel,
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                minimumSize: const Size(44, 48),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
