import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:vibebuy/core/network/network_info.dart';
import 'package:vibebuy/features/authentication/data/datasources/auth_local_datasource.dart';
import 'package:vibebuy/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:vibebuy/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:vibebuy/features/authentication/domain/repositories/auth_repository.dart';
import 'package:vibebuy/features/authentication/domain/usecase/get_current_user_usecase.dart' hide SignInWithFacebookUseCase, SendOtpUseCase;
import 'package:vibebuy/features/authentication/domain/usecase/sign_in_usecase.dart' hide SignInUseCase, SignInWithGoogleUseCase;
import 'package:vibebuy/features/authentication/domain/usecase/sign_up_usecase.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_event.dart';

final sl = GetIt.instance;

void initAuthFeature() {
  // BLoC
  if (!sl.isRegistered<AuthBloc>()) {
    sl.registerLazySingleton(() => AuthBloc(
      getCurrentUserUseCase: sl<GetCurrentUserUseCase>(),
      signInUseCase: sl<SignInUseCase>(),
      signInWithGoogleUseCase: sl<SignInWithGoogleUseCase>(),
      signInWithFacebookUseCase: sl<SignInWithFacebookUseCase>(),
      signInWithEmailAndPasswordUseCase: sl<SignInWithEmailAndPasswordUseCase>(),
      signUpWithEmailAndPasswordUseCase: sl<SignUpWithEmailAndPasswordUseCase>(),
      signUpWithGoogleUseCase: sl<SignUpWithGoogleUseCase>(),
      signUpWithFacebookUseCase: sl<SignUpWithFacebookUseCase>(),
      sendOtpUseCase: sl<SendOtpUseCase>(),
      signInWithPhoneNumberUseCase: sl<SignInWithPhoneNumberUseCase>(),
      signUpWithPhoneNumberUseCase: sl<SignUpWithPhoneNumberUseCase>(),
      signOutUseCase: sl<SignOutUseCase>(),
      authRepository: sl<AuthRepository>(), 
      verifyOtpUseCase: sl<VerifyOtpUseCase>(),
    )..add(const AuthStatusChecked()));
  }

  // Use Cases
  if (!sl.isRegistered<GetCurrentUserUseCase>()) {
    sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  }
  if (!sl.isRegistered<SignInUseCase>()) {
    sl.registerLazySingleton(() => SignInUseCase(sl()));
  }
  if (!sl.isRegistered<SignInWithGoogleUseCase>()) {
    sl.registerLazySingleton(() => SignInWithGoogleUseCase(sl()));
  }
  if (!sl.isRegistered<SignInWithFacebookUseCase>()) {
    sl.registerLazySingleton(() => SignInWithFacebookUseCase(sl()));
  }
  if (!sl.isRegistered<SignInWithEmailAndPasswordUseCase>()) {
    sl.registerLazySingleton(() => SignInWithEmailAndPasswordUseCase(sl()));
  }
  if (!sl.isRegistered<SignUpWithEmailAndPasswordUseCase>()) {
    sl.registerLazySingleton(() => SignUpWithEmailAndPasswordUseCase(sl()));
  }
  if (!sl.isRegistered<SignUpWithGoogleUseCase>()) {
    sl.registerLazySingleton(() => SignUpWithGoogleUseCase(sl()));
  }
  if (!sl.isRegistered<SignUpWithFacebookUseCase>()) {
    sl.registerLazySingleton(() => SignUpWithFacebookUseCase(sl()));
  }
  if (!sl.isRegistered<SendOtpUseCase>()) {
    sl.registerLazySingleton(() => SendOtpUseCase(sl()));
  }
  if (!sl.isRegistered<SignInWithPhoneNumberUseCase>()) {
    sl.registerLazySingleton(() => SignInWithPhoneNumberUseCase(sl()));
  }
  if (!sl.isRegistered<SignUpWithPhoneNumberUseCase>()) {
    sl.registerLazySingleton(() => SignUpWithPhoneNumberUseCase(sl()));
  }
  if (!sl.isRegistered<SignOutUseCase>()) {
    sl.registerLazySingleton(() => SignOutUseCase(sl()));
  }

  if (!sl.isRegistered<VerifyOtpUseCase>()) {
  sl.registerLazySingleton<VerifyOtpUseCase>(() => VerifyOtpUseCase(sl<AuthRepository>()));
}

  // Repository
  if (!sl.isRegistered<AuthRepository>()) {
    sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(), // Ensure this is registered!
      networkInfo: sl<NetworkInfo>(),
      firebaseAuth: sl<FirebaseAuth>(),
    ));
  }

  // Remote Data Source
  if (!sl.isRegistered<AuthRemoteDataSource>()) {
    sl.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(
      firebaseAuth: sl<FirebaseAuth>(),
      googleSignIn: sl<GoogleSignIn>(),
      facebookAuth: sl<FacebookAuth>(), firestore: sl(),
    ));
  }
}

