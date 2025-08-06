import 'package:get_it/get_it.dart';
import 'package:vibebuy/features/checkout/data/datasources/address_remote_datasource.dart';
import 'package:vibebuy/features/checkout/data/repositories/address_repository_impl.dart';
import 'package:vibebuy/features/checkout/domain/repositories/address_repository.dart';
import 'package:vibebuy/features/checkout/domain/usecases/address_usecases.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/address_bloc.dart';

final sl = GetIt.instance;

void initAddressFeature() {
  // BLoC
  sl.registerFactory(() => AddressBloc(
        getAddressesUseCase: sl(),
        addAddressUseCase: sl(),
        updateAddressUseCase: sl(),
        deleteAddressUseCase: sl(),
      ));

  // Use Cases
  sl.registerLazySingleton<AddAddressUseCase>(
    () => AddAddressUseCase(sl<AddressRepository>()),
  );
  sl.registerLazySingleton<GetAddressesUseCase>(
    () => GetAddressesUseCase(sl<AddressRepository>()),
  );
  sl.registerLazySingleton(() => UpdateAddressUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAddressUseCase(sl()));

  // Repository
  sl.registerLazySingleton<AddressRepository>(
      () => AddressRepositoryImpl(remoteDataSource: sl()));

  // Data Sources
  sl.registerLazySingleton<AddressRemoteDataSource>(
      () => AddressRemoteDataSourceImpl(firestore: sl()));
}
