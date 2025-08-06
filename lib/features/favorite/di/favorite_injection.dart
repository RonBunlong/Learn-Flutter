import 'package:get_it/get_it.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/favorite/data/datasources/favorite_remote_datasource.dart';
import 'package:vibebuy/features/favorite/data/repositories/favorite_repository_impl.dart';
import 'package:vibebuy/features/favorite/domain/repositories/favorite_repository.dart';
import 'package:vibebuy/features/favorite/domain/usecases/favorite_usecases.dart';
import 'package:vibebuy/features/favorite/presentation/bloc/favorite_bloc.dart';

// The service locator instance
final sl = GetIt.instance;

void initFavoriteFeature() {
  // --- Data Source ---
  if (!sl.isRegistered<FavoriteRemoteDataSource>()) {
    sl.registerLazySingleton<FavoriteRemoteDataSource>(
        // CORRECTED: Removed the unnecessary 'sharedPreferences' parameter.
        () => FavoriteRemoteDataSourceImpl(firestore: sl()));
  }

  // --- Repository ---
  if (!sl.isRegistered<FavoriteRepository>()) {
    sl.registerLazySingleton<FavoriteRepository>(() =>
        FavoriteRepositoryImpl(remoteDataSource: sl<FavoriteRemoteDataSource>()));
  }

  // --- Use Cases ---
  if (!sl.isRegistered<GetFavoritesUseCase>()) {
    sl.registerLazySingleton(() => GetFavoritesUseCase(sl<FavoriteRepository>()));
  }
  if (!sl.isRegistered<AddFavoriteUseCase>()) {
    sl.registerLazySingleton(() => AddFavoriteUseCase(sl<FavoriteRepository>()));
  }
  if (!sl.isRegistered<RemoveFavoriteUseCase>()) {
    sl.registerLazySingleton(() => RemoveFavoriteUseCase(sl<FavoriteRepository>()));
  }

  // --- BLoC ---
  if (!sl.isRegistered<FavoriteBloc>()) {
    sl.registerLazySingleton(() => FavoriteBloc(
          getFavoritesUseCase: sl<GetFavoritesUseCase>(),
          addFavoriteUseCase: sl<AddFavoriteUseCase>(),
          removeFavoriteUseCase: sl<RemoveFavoriteUseCase>(),
          authBloc: sl<AuthBloc>(),
          // CORRECTED: Removed the unnecessary 'favoriteRepository' parameter.
        ));
  }
}
