// import 'dart:nativewrappers/_internal/vm/lib/ffi_allocation_patch.dart';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';
import 'package:vibebuy/features/authentication/domain/repositories/auth_repository.dart';

// --- Use Cases ---
class GetCurrentUserUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;
  GetCurrentUserUseCase(this.repository);
  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) =>
      repository.getCurrentUser();
}

class SignInUseCase implements UseCase<UserEntity, SignInParams> {
  final AuthRepository repository;
  SignInUseCase(this.repository);
  @override
  Future<Either<Failure, UserEntity>> call(SignInParams params) =>
      repository.signInWithEmailAndPassword(params.email, params.password);
}

class SignUpUseCase implements UseCase<UserEntity, SignUpParams> {
  final AuthRepository repository;
  SignUpUseCase(this.repository);
  @override
  Future<Either<Failure, UserEntity>> call(SignUpParams params) =>
      repository.signUpWithEmailAndPassword(params.name, params.email, params.password);
}

class SignInWithGoogleUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;
  SignInWithGoogleUseCase(this.repository);
  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) =>
      repository.signInWithGoogle();
}

class SignInWithFacebookUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;
  SignInWithFacebookUseCase(this.repository);
  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) =>
      repository.signInWithFacebook();
}

class SendOtpUseCase implements UseCase<String, String> {
  final AuthRepository repository;
  SendOtpUseCase(this.repository);
  @override
  Future<Either<Failure, String>> call(String params) =>
      repository.sendOtp(params);
}

class VerifyOtpUseCase implements UseCase<UserEntity, VerifyOtpParams> {
  final AuthRepository repository;
  VerifyOtpUseCase(this.repository);
  @override
  Future<Either<Failure, UserEntity>> call(VerifyOtpParams params) =>
      repository.verifyOtp(
          verificationId: params.verificationId, smsCode: params.smsCode);
}

class SignOutUseCase implements UseCase<void, NoParams> {
  final AuthRepository repository;
  SignOutUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(NoParams params) => repository.signOut();
}

// --- Params Objects ---
class SignInParams extends Equatable {
  final String email;
  final String password;
  const SignInParams({required this.email, required this.password});
  @override
  List<Object> get props => [email, password];
}

class SignUpParams extends Equatable {
  final String name;
  final String email;
  final String password;
  const SignUpParams(
      {required this.name, required this.email, required this.password});
  @override
  List<Object> get props => [name, email, password];
}

class VerifyOtpParams extends Equatable {
  final String verificationId;
  final String smsCode;
  const VerifyOtpParams({required this.verificationId, required this.smsCode});
  @override
  List<Object> get props => [verificationId, smsCode];
}
