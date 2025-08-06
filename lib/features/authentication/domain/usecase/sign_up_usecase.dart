import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';
import 'package:vibebuy/features/authentication/domain/repositories/auth_repository.dart';

class SignUpUseCase implements UseCase<UserEntity, SignUpParams> {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignUpParams params) async {
    return await repository.signUpWithEmailAndPassword(params.username, params.email, params.password);
  }
}

class SignUpWithEmailAndPasswordUseCase implements UseCase<UserEntity, SignUpParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignUpWithEmailAndPasswordUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignUpParams params) async {
    return await repository.signInWithEmailAndPassword(params.email, params.password,);
  }
}

/// Use case for signing up a user with Google.
class SignUpWithGoogleUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignUpWithGoogleUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) async {
    return await repository.signUpWithGoogle();
  }
}

/// Use case for signing up a user with Facebook.
class SignUpWithFacebookUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignUpWithFacebookUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) async {
    return await repository.signUpWithFacebook();
  }
}

/// Use case for signing up a user with phone number and SMS code.
class SignUpWithPhoneNumberUseCase implements UseCase<UserEntity, SignUpPhoneParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignUpWithPhoneNumberUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignUpPhoneParams params) async {
    return await repository.signUpWithPhoneNumber(params.verificationId, params.smsCode, params.username);
  }
}

/// Parameters for [SignUpWithEmailAndPasswordUseCase].
class SignUpParams extends Equatable {
  final String username;
  final String email;
  final String password;

  /// Constructor for [SignUpParams].
  const SignUpParams({required this.username, required this.email, required this.password});

  @override
  List<Object> get props => [username, email, password];
}

/// Parameters for [SignUpWithPhoneNumberUseCase].
class SignUpPhoneParams extends Equatable {
  final String verificationId;
  final String smsCode;
  final String username;

  const SignUpPhoneParams({
    required this.verificationId,
    required this.smsCode,
    required this.username,
  });

  @override
  List<Object> get props => [verificationId, smsCode, username];
}