import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vibebuy/features/profile/domain/usecases/get_order_history_usecase.dart';
import 'package:vibebuy/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:vibebuy/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';
import 'package:vibebuy/features/profile/domain/usecases/cancel_order_usecase.dart';
import 'package:vibebuy/features/profile/domain/usecases/get_order_detail_usecase.dart';
import 'package:vibebuy/features/profile/domain/usecases/update_user_profile_usecase.dart';
import 'package:vibebuy/features/profile/domain/usecases/upload_profile_picture_usecase.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_detail_bloc.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_history_bloc.dart';
import 'package:vibebuy/features/profile/presentation/bloc/profile_bloc.dart';

final sl = GetIt.instance;

void initProfileFeature() {
  // BLoCs
  sl.registerFactory(
    () => ProfileBloc(
      updateUserProfileUseCase: sl<UpdateUserProfileUseCase>(),
      uploadProfilePictureUseCase: sl<UploadProfilePictureUseCase>(),
    ),
  );
  sl.registerFactory(
    () => OrderHistoryBloc(
      getOrderHistoryUseCase: sl<GetOrderHistoryUseCase>(),
      cancelOrderUseCase: sl<CancelOrderUseCase>(),
    ),
  );
  sl.registerFactory(
    () => OrderDetailBloc(
      getOrderDetailUseCase: sl<GetOrderDetailUseCase>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton(() => UpdateUserProfileUseCase(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => UploadProfilePictureUseCase(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => GetOrderHistoryUseCase(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => GetOrderDetailUseCase(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => CancelOrderUseCase(sl<ProfileRepository>()));

  // Repository
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl<ProfileRemoteDataSource>(),
      firebaseStorage: sl<FirebaseStorage>(),
    ),
  );

  // Data Sources
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      firestore: sl<FirebaseFirestore>(),
      storage: sl<FirebaseStorage>(),
      auth: sl<FirebaseAuth>(),
    ),
  );

  // External Dependencies
  if (!sl.isRegistered<ImagePicker>()) {
    sl.registerLazySingleton(() => ImagePicker());
  }
}
