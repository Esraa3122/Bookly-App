import 'package:bookly/constants.dart';
import 'package:bookly/core/utils/api_service.dart';
import 'package:bookly/features/home/data/data_sources/home_local_data_source.dart';
import 'package:bookly/features/home/data/data_sources/home_remote_data_source.dart';
import 'package:bookly/features/home/data/repos/home_repo_impl.dart';
import 'package:bookly/features/home/domain/entities/book_entity.dart';
import 'package:bookly/features/home/domain/repos/home_repo.dart';
import 'package:bookly/features/library/data/reading_store.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

final getIt = GetIt.instance;

// A locked or unavailable box should not prevent the bundled reader from opening.
Future<Box<T>?> _open<T>(String name) async {
  try {
    return await Hive.openBox<T>(name);
  } catch (_) {
    return null;
  }
}

Future<void> setupServiceLocator() async {
  bool supported = true;
  try {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(BookEntityAdapter());
  } catch (_) {
    supported = false;
  }
  final local = HomeLocalDataSource(
    supported ? await _open<BookEntity>(kFeaturedBox) : null,
    supported ? await _open<BookEntity>(kNewestBox) : null,
  );
  getIt.registerSingleton(
    ReadingStore(
      supported ? await _open<BookEntity>(kLibrary) : null,
      supported ? await _open<dynamic>(kPreferences) : null,
    ),
  );
  final api = ApiService(
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 9),
      ),
    ),
  );
  getIt.registerSingleton<HomeRepo>(
    HomeRepoImpl(HomeRemoteDataSource(api), local),
  );
}
