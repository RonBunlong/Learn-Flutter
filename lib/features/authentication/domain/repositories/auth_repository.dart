import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';

abstract class AuthRepository {

  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(String email, String password, String username);

  Future<Either<Failure, UserEntity>> signUpWithGoogle();

  Future<Either<Failure, UserEntity>> signUpWithFacebook();

  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(String email, String password);

  Future<Either<Failure, UserEntity>> signInWithGoogle();

  Future<Either<Failure, UserEntity>> signInWithFacebook();

  Future<Either<Failure, String>> sendOtp(String phoneNumber);

  Future<Either<Failure, UserEntity>> signInWithPhoneNumber(String verificationId, String smsCode);

  Future<Either<Failure, UserEntity>> signUpWithPhoneNumber(String verificationId, String smsCode, String username);

  Future<Either<Failure, void>> signOut();

  Future<Either<Failure, UserEntity>> getCurrentUser();

  Stream<UserEntity?> get authStateChanges;

  Future<Either<Failure, UserEntity>> verifyOtp({required String verificationId, required String smsCode});
}

