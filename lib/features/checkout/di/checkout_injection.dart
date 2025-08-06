import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/checkout/data/datasources/order_remote_datasource.dart';
import 'package:vibebuy/features/checkout/data/repositories/checkout_repository_impl.dart';
import 'package:vibebuy/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:vibebuy/features/checkout/domain/usecases/place_order_usecase.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_bloc.dart';

final sl = GetIt.instance;

void initCheckoutFeature() {

  // BLoC
  sl.registerFactory(
    () => CheckoutBloc(
      placeOrderUseCase: sl<PlaceOrderUseCase>(),
      authBloc: sl<AuthBloc>(),
    ),
  );

  // UseCase
  sl.registerLazySingleton(() => PlaceOrderUseCase(sl<CheckoutRepository>()));

  // Repository
  sl.registerLazySingleton<CheckoutRepository>(
    () => CheckoutRepositoryImpl(
      orderRemoteDataSource: sl<OrderRemoteDataSource>(),
    ),
  );

  // DataSource
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(firestore: sl<FirebaseFirestore>()),
  );
}

