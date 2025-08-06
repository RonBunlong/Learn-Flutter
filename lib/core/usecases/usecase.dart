// lib/core/usecases/usecase.dart
import 'package:dartz/dartz.dart'; // For Either
import 'package:equatable/equatable.dart';

import '../errors/failures.dart';

/// Abstract base class for all use cases in the application.
///
/// A use case represents a single, specific business operation.
/// It takes a `Params` object (or `NoParams` if no input is needed)
/// and returns a `Future` of `Either<Failure, Type>`, where `Type` is
/// the return type of the use case.
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Represents no parameters for a use case that doesn't require any input.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
