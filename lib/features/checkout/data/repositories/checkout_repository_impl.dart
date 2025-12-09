import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/cart/data/models/cart_item_model.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/data/datasources/order_remote_datasource.dart';
import 'package:vibebuy/features/checkout/data/models/address_model.dart';
import 'package:vibebuy/features/checkout/data/models/order_model.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/checkout/domain/repositories/checkout_repository.dart';

class CheckoutRepositoryImpl implements CheckoutRepository {
  final OrderRemoteDataSource orderRemoteDataSource;

  CheckoutRepositoryImpl({
    required this.orderRemoteDataSource,
  });

  @override
  Future<Either<Failure, OrderEntity>> placeOrder({
    required String userId,
    required List<CartItemEntity> items,
    required AddressEntity shippingAddress,
  }) async {
    try {
      // Calculate totals
      final subtotal = items.fold(
          0.0, (sum, item) => sum + (item.product.price * item.quantity));
      const shippingCost = 3.00;
      final total = subtotal + shippingCost;

      final addressModel = AddressModel(
        id: shippingAddress.id,
        fullName: shippingAddress.fullName,
        addressLine1: shippingAddress.addressLine1,
        addressLine2: shippingAddress.addressLine2,
        city: shippingAddress.city,
        state: shippingAddress.state,
        postalCode: shippingAddress.postalCode,
        country: shippingAddress.country,
        phoneNumber: shippingAddress.phoneNumber,
      );

      final itemModels = items
          .map((item) => CartItemModel(
                id: item.id,
                product: item.product,
                quantity: item.quantity,
                selectedVariant: item.selectedVariant,
              ))
          .toList();
      final orderModel = OrderModel(
        id: '', // The datasource will generate the ID
        userId: userId,
        items: itemModels,
        shippingAddress: addressModel,
        subtotal: subtotal,
        shippingCost: shippingCost,
        total: total,
        status: 'processing',
        createdAt: DateTime.now(), paymentMethod: '', isPaid: false,
      );

      final createdOrder = await orderRemoteDataSource.createOrder(orderModel);
      return Right(createdOrder);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> processPayment({
    required String orderId,
    required String paymentMethodNonce,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return const Right(null);
  }
}

