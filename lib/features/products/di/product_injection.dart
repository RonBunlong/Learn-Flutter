import 'package:get_it/get_it.dart';
import 'package:vibebuy/features/products/data/datasources/product_remote_datasource.dart';
import 'package:vibebuy/features/products/data/repositories/product_repository_impl.dart';
import 'package:vibebuy/features/products/domain/repositories/product_repository.dart';
import 'package:vibebuy/features/products/domain/usecases/filter_products_by_category_usecase.dart';
import 'package:vibebuy/features/products/domain/usecases/get_all_products_usecase.dart';
import 'package:vibebuy/features/products/domain/usecases/get_categories_usecase.dart';
import 'package:vibebuy/features/products/domain/usecases/get_product_detail_usecase.dart';
import 'package:vibebuy/features/products/domain/usecases/search_products_usecase.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_bloc.dart';
import 'package:vibebuy/features/products/presentation/bloc/product_detail_bloc.dart';

final sl = GetIt.instance;

void initProductFeature() {
  // --- Data Source ---
  if (!sl.isRegistered<ProductRemoteDataSource>()) {
    sl.registerLazySingleton<ProductRemoteDataSource>(
        () => ProductRemoteDataSourceImpl(firestore: sl()));
  }

  // --- Repository ---
  if (!sl.isRegistered<ProductRepository>()) {
    sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(
          remoteDataSource: sl<ProductRemoteDataSource>(),
          networkInfo: sl(),
        ));
  }

  // --- Use Cases ---
  if (!sl.isRegistered<GetAllProductsUseCase>()) {
    sl.registerLazySingleton(() => GetAllProductsUseCase(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<SearchProductsUseCase>()) {
    sl.registerLazySingleton(() => SearchProductsUseCase(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<GetCategoriesUseCase>()) {
    sl.registerLazySingleton(() => GetCategoriesUseCase(sl<ProductRepository>()));
  }
  if (!sl.isRegistered<GetProductDetailUseCase>()) {
    sl.registerLazySingleton(() => GetProductDetailUseCase(sl<ProductRepository>()));
  }
  // CORRECTED: Added the missing registration for the new use case.
  if (!sl.isRegistered<FilterProductsByCategoryUseCase>()) {
    sl.registerLazySingleton(() => FilterProductsByCategoryUseCase(sl<ProductRepository>()));
  }

  // --- BLoCs ---
  if (!sl.isRegistered<ProductBloc>()) {
    sl.registerFactory(() => ProductBloc(
          getAllProductsUseCase: sl<GetAllProductsUseCase>(),
          searchProductsUseCase: sl<SearchProductsUseCase>(),
          getCategoriesUseCase: sl<GetCategoriesUseCase>(),
          // CORRECTED: Pass the new use case to the BLoC's constructor.
          filterProductsByCategoryUseCase: sl<FilterProductsByCategoryUseCase>(),
        ));
  }
  if (!sl.isRegistered<ProductDetailBloc>()) {
    sl.registerFactory(() => ProductDetailBloc(
          getProductDetailUseCase: sl<GetProductDetailUseCase>(),
        ));
  }
}
