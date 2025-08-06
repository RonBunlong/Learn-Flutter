import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';

/// The abstract repository for handling checkout operations.
abstract class CheckoutRepository {
  /// Places an order and saves it to the backend.
  Future<Either<Failure, OrderEntity>> placeOrder({
    required String userId,
    required List<CartItemEntity> items,
    required AddressEntity shippingAddress,
  });

  /// Processes the payment for an order.
  /// This would typically involve communicating with a payment gateway like Stripe.
  Future<Either<Failure, void>> processPayment({
    required String orderId,
    required String paymentMethodNonce, // A token from the payment provider
  });
}
