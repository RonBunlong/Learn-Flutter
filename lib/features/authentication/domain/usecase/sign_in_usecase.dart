import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';
import 'package:vibebuy/features/authentication/domain/repositories/auth_repository.dart';

/// Use case for signing in a user with email and password.
class SignInUseCase implements UseCase<UserEntity, SignInParams> {
  final AuthRepository repository;

  SignInUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignInParams params) async {
    return await repository.signInWithEmailAndPassword(
      params.password,
      params.password,
    );
  }
}

class SignInWithEmailAndPasswordUseCase
    implements UseCase<UserEntity, SignInParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignInWithEmailAndPasswordUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignInParams params) async {
    return await repository.signInWithEmailAndPassword(
        params.email, params.password,
    );
  }
}

/// Use case for signing in a user with Google.
class SignInWithGoogleUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignInWithGoogleUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) async {
    return await repository.signInWithGoogle();
  }
}

/// Use case for signing in a user with Facebook.
class SignInWithFacebookUseCase implements UseCase<UserEntity, NoParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignInWithFacebookUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(NoParams params) async {
    return await repository.signInWithFacebook();
  }
}

/// Use case for sending OTP to a phone number.
class SendOtpUseCase implements UseCase<String, SendOtpParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SendOtpUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(SendOtpParams params) async {
    return await repository.sendOtp(params.phoneNumber);
  }
}

/// Use case for signing in a user with phone number and SMS code.
class SignInWithPhoneNumberUseCase
    implements UseCase<UserEntity, SignInPhoneParams> {
  final AuthRepository repository;

  /// Constructor requiring an [AuthRepository] instance.
  SignInWithPhoneNumberUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignInPhoneParams params) async {
    return await repository.signInWithPhoneNumber(
        params.verificationId, params.smsCode);
  }
}

/// Parameters for [SignInWithEmailAndPasswordUseCase].
class SignInParams extends Equatable {
  final String email;
  final String password;

  /// Constructor for [SignInParams].
  const SignInParams({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

/// Parameters for [SendOtpUseCase].
class SendOtpParams extends Equatable {
  final String phoneNumber;

  const SendOtpParams({required this.phoneNumber});

  @override
  List<Object> get props => [phoneNumber];
}

/// Parameters for [SignInWithPhoneNumberUseCase].
class SignInPhoneParams extends Equatable {
  final String verificationId;
  final String smsCode;

  const SignInPhoneParams(
      {required this.verificationId, required this.smsCode});

  @override
  List<Object> get props => [verificationId, smsCode];
}

/// Parameters required for the [SignInUseCase].
// class SignInParams extends Equatable {
//   final String email;
//   final String password;

//   const SignInParams({required this.email, required this.password});

//   @override
//   List<Object> get props => [email, password];
// }
