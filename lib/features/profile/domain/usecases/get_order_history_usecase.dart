import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';

/// Use case for getting a user's order history.
class GetOrderHistoryUseCase implements UseCase<List<OrderEntity>, GetOrderHistoryParams> {
  final ProfileRepository repository;

  GetOrderHistoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<OrderEntity>>> call(GetOrderHistoryParams params) async {
    return await repository.getOrderHistory(params.userId);
  }
}

/// Parameters required for the [GetOrderHistoryUseCase].
class GetOrderHistoryParams extends Equatable {
  final String userId;
  const GetOrderHistoryParams({required this.userId});
  @override
  List<Object> get props => [userId];
}
