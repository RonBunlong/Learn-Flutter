import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';

class GetOrderDetailUseCase implements UseCase<OrderEntity, GetOrderDetailParams> {
  final ProfileRepository repository;
  GetOrderDetailUseCase(this.repository);

  @override
  Future<Either<Failure, OrderEntity>> call(GetOrderDetailParams params) async {
    return await repository.getOrderDetail(params.orderId, params.userId);
  }
}

class GetOrderDetailParams extends Equatable {
  final String orderId;
  final String userId;
  const GetOrderDetailParams({required this.orderId, required this.userId});
  @override
  List<Object> get props => [orderId, userId];
}

