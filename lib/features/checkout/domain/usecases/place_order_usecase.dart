import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/checkout/domain/repositories/checkout_repository.dart';

/// Use case for placing a new order.
class PlaceOrderUseCase implements UseCase<OrderEntity, PlaceOrderParams> {
  final CheckoutRepository repository;

  PlaceOrderUseCase(this.repository);

  @override
  Future<Either<Failure, OrderEntity>> call(PlaceOrderParams params) async {
    return await repository.placeOrder(
      userId: params.userId,
      items: params.items,
      shippingAddress: params.shippingAddress,
    );
  }
}

class PlaceOrderParams extends Equatable {
  final String userId;
  final List<CartItemEntity> items;
  final AddressEntity shippingAddress;

  const PlaceOrderParams({
    required this.userId,
    required this.items,
    required this.shippingAddress,
  });

  @override
  List<Object?> get props => [userId, items, shippingAddress];
}
