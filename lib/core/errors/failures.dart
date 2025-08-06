// lib/core/errors/failures.dart
import 'package:equatable/equatable.dart';

/// Base class for all custom failures in the application.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

/// Failure representing a server-side error.
class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

/// Failure representing a caching-related error.
class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}

/// Failure representing an authentication-related error.
class AuthFailure extends Failure {
  const AuthFailure(String message) : super(message);
}

/// Failure representing a lack of internet connection.
class NoInternetFailure extends Failure {
  const NoInternetFailure(String message) : super(message);
}

/// Failure representing invalid input provided by the user.
class InvalidInputFailure extends Failure {
  const InvalidInputFailure(String message) : super(message);
}

/// Failure representing an unexpected or unknown error.
class UnknownFailure extends Failure {
  const UnknownFailure(String message) : super(message);
}
