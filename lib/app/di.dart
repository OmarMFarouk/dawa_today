import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/net/connectivity_cubit.dart';
import '../data/local/app_database.dart';
import '../data/local/catalog.dart';
import '../data/remote/drugs_api.dart';
import '../data/repos/drug_repository.dart';
import '../data/repos/library_repository.dart';
import '../data/repos/settings_repository.dart';
import '../features/details/details_cubit.dart';
import '../features/home/catalog_update_cubit.dart';
import '../features/library/library_cubit.dart';
import '../features/scan/ocr_service.dart';
import '../features/scan/scan_cubit.dart';
import '../features/search/search_cubit.dart';
import '../features/settings/settings_cubit.dart';
import '../data/models/product.dart';

final sl = GetIt.instance;

/// Composition root. Singletons for shared state, factories for per-screen state.
Future<void> setupDi() async {
  final prefs = await SharedPreferences.getInstance();
  final db = await AppDatabase.open();
  final catalog = await Catalog.open();

  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<AppDatabase>(db)
    ..registerSingleton<Catalog>(catalog)
    ..registerLazySingleton<http.Client>(http.Client.new)
    ..registerLazySingleton(() => DrugsApi(sl()))
    ..registerLazySingleton(() => DrugRepository(sl(), sl(), sl()))
    ..registerLazySingleton(() => LibraryRepository(sl(), sl()))
    ..registerLazySingleton(() => SettingsRepository(sl()))
    ..registerLazySingleton(() => OCRService(sl()))
    ..registerLazySingleton(() => SettingsCubit(sl()))
    ..registerLazySingleton(() => CatalogUpdateCubit(sl(), sl(), sl(), sl()))
    ..registerLazySingleton(() => ConnectivityCubit(Connectivity()))
    ..registerLazySingleton(() => LibraryCubit(sl(), sl())..load())
    ..registerLazySingleton(() => ScanCubit(sl(), sl())..loadHistory())
    ..registerFactory(() => SearchCubit(sl()))
    ..registerFactoryParam<DetailsCubit, Product, void>(
      (p, _) => DetailsCubit(sl(), p),
    );

  sl<DrugRepository>().prune();
  sl<CatalogUpdateCubit>().check(); // not awaited; once a day, never forced
}
