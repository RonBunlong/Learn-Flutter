import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';

class CancelOrderUseCase implements UseCase<void, CancelOrderParams> {
  final ProfileRepository repository;

  CancelOrderUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(CancelOrderParams params) async {
    return await repository.cancelOrder(userId: params.userId, orderId: params.orderId);
  }
}

class CancelOrderParams extends Equatable {
  final String userId;
  final String orderId;

  const CancelOrderParams({required this.userId, required this.orderId});

  @override
  List<Object> get props => [userId, orderId];
}
