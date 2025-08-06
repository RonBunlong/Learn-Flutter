import 'package:get_it/get_it.dart';
import 'package:uuid/uuid.dart';
import 'package:vibebuy/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:vibebuy/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:vibebuy/features/cart/domain/repositories/cart_repository.dart';
import 'package:vibebuy/features/cart/domain/usecases/add_to_cart_usecase.dart';
import 'package:vibebuy/features/cart/domain/usecases/clear_cart_usecase.dart';
import 'package:vibebuy/features/cart/domain/usecases/get_cart_items_usecase.dart' hide AddToCartUseCase, ClearCartUseCase;
import 'package:vibebuy/features/cart/presentation/bloc/cart_bloc.dart';

final sl = GetIt.instance;

void initCartFeature() {
  // BLoC
  sl.registerFactory(
    () => CartBloc(
      getCartItemsUseCase: sl(),
      addToCartUseCase: sl(),
      removeFromCartUseCase: sl(),
      updateCartItemQuantityUseCase: sl(),
      clearCartUseCase: sl(), authBloc: sl(),
      // authBloc: sl(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetCartItemsUseCase(sl()));
  sl.registerLazySingleton(() => AddToCartUseCase(sl()));
  sl.registerLazySingleton(() => RemoveFromCartUseCase(sl()));
  sl.registerLazySingleton(() => UpdateCartItemQuantityUseCase(sl()));
  sl.registerLazySingleton(() => ClearCartUseCase(sl()));

  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(
      remoteDataSource: sl(),
      uuid: sl(),
    ),
  );

  sl.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(firestore: sl()),
  );

  sl.registerLazySingleton(() => const Uuid());
}
