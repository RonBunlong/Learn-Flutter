import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/network/network_info.dart';
import 'package:vibebuy/features/authentication/data/datasources/auth_local_datasource.dart';
import 'package:vibebuy/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:vibebuy/features/authentication/data/models/user_model.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';
import 'package:vibebuy/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;
  // final FirebaseAuth firebaseAuth;

  /// Constructor requiring instances of remote data source, local data source, and network info.
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo, required Object firebaseAuth,
  });

  Future<Either<Failure, UserEntity>> _authenticateCall(
      Future<UserModel> Function() call) async {
    if (await networkInfo.isConnected) {
      try {
        final UserModel userModel = await call();
        return Right(userModel.toEntity());
      } on AuthException catch (e) {
        return Left(AuthFailure(e.message));
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } on Exception catch (e) {
        return Left(UnknownFailure(e.toString()));
      }
    } else {
      return const Left(NoInternetFailure('No internet connection.'));
    }
  }


  Future<Either<Failure, void>> _signOutCall(
      Future<void> Function() call) async {
    if (await networkInfo.isConnected) {
      try {
        await call();
        await localDataSource.clearUserToken(); // Clear token on sign out
        return const Right(null);
      } on AuthException catch (e) {
        return Left(AuthFailure(e.message));
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(e.message));
      } on Exception catch (e) {
        return Left(UnknownFailure(e.toString()));
      }
    } else {
      return const Left(NoInternetFailure('No internet connection.'));
    }
  }

  /// Helper function for OTP sending calls.
  Future<Either<Failure, String>> _otpCall(
      Future<String> Function() call) async {
    if (await networkInfo.isConnected) {
      try {
        final verificationId = await call();
        return Right(verificationId);
      } on AuthException catch (e) {
        return Left(AuthFailure(e.message));
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      } on Exception catch (e) {
        return Left(UnknownFailure(e.toString()));
      }
    } else {
      return const Left(NoInternetFailure('No internet connection.'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(
      String email, String password, String username) {
    return _authenticateCall(() =>
        remoteDataSource.signUpWithEmailAndPassword(email, password, username));
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithGoogle() {
    return _authenticateCall(() => remoteDataSource.signUpWithGoogle());
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithFacebook() {
    return _authenticateCall(() => remoteDataSource.signUpWithFacebook());
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
      String email, String password) {
    return _authenticateCall(
        () => remoteDataSource.signInWithEmailAndPassword(email, password));
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() {
    return _authenticateCall(() => remoteDataSource.signInWithGoogle());
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithFacebook() {
    return _authenticateCall(() => remoteDataSource.signInWithFacebook());
  }

  @override
  Future<Either<Failure, String>> sendOtp(String phoneNumber) {
    return _otpCall(() => remoteDataSource.sendOtp(phoneNumber));
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithPhoneNumber(
      String verificationId, String smsCode) {
    return _authenticateCall(
        () => remoteDataSource.signInWithOtp(verificationId, smsCode));
  }

  @override
  Future<Either<Failure, UserEntity>> signUpWithPhoneNumber(
      String verificationId, String smsCode, String username) {
    return _authenticateCall(() =>
        remoteDataSource.signUpWithOtp(verificationId, smsCode, username));
  }

  @override
  Future<Either<Failure, void>> signOut() {
    return _signOutCall(() => remoteDataSource.signOut());
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final userModel = remoteDataSource.getCurrentUser();
      if (userModel != null) {
        // Optionally, you could try to get a token from local storage here
        // to verify session persistence if not relying solely on Firebase's internal state.
        return Right(userModel.toEntity());
      } else {
        return const Left(AuthFailure('No authenticated user.'));
      }
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on Exception catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return remoteDataSource.authStateChanges.map((user) {
      return user != null
          ? UserModel(
              id: user.uid,
              email: user.email ?? '',
              username: user.displayName ??'',
              photoUrl: user.photoURL, createdAt: '')
          : null;
    });
  }
  
  @override
  Future<Either<Failure, UserEntity>> verifyOtp({required String verificationId, required String smsCode}) {
    // TODO: implement verifyOtp
    throw UnimplementedError();
  }
}
