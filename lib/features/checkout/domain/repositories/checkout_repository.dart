import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';

abstract class CheckoutRepository {
  Future<Either<Failure, OrderEntity>> placeOrder({
    required String userId,
    required List<CartItemEntity> items,
    required AddressEntity shippingAddress,
  });

  Future<Either<Failure, void>> processPayment({
    required String orderId,
    required String paymentMethodNonce,
  });
}
