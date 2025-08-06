// lib/core/errors/exceptions.dart

/// Base class for all custom exceptions in the application.
abstract class AppExceptions implements Exception {
  final String message;
  const AppExceptions(this.message);

  @override
  String toString() => 'AppException: $message';
}

/// Exception thrown when there's an issue with a remote data source (e.g., API call).
class ServerException extends AppExceptions {
  const ServerException(String message) : super(message);
}

/// Exception thrown when there's an issue with a local data source (e.g., shared preferences, database).
class CacheException extends AppExceptions {
  const CacheException(String message) : super(message);
}

/// Exception thrown for authentication-related errors.
class AuthException extends AppExceptions {
  const AuthException(String message) : super(message);
}

/// Exception thrown when the device has no internet connection.
class NoInternetException extends AppExceptions {
  const NoInternetException(String message) : super(message);
}

/// Exception thrown for invalid input data.
class InvalidInputException extends AppExceptions {
  const InvalidInputException(String message) : super(message);
}

/// Exception thrown for unexpected or unknown errors.
class UnknownException extends AppExceptions {
  const UnknownException(String message) : super(message);
}
