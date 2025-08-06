import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

abstract class CartRepository {
  Future<Either<Failure, List<CartItemEntity>>> getCartItems(String userId);

  Future<Either<Failure, CartItemEntity>> addToCart({
    required String userId,
    required ProductEntity product,
    Map<String, dynamic>? selectedVariant,
    required int quantity,
  });

  Future<Either<Failure, void>> removeFromCart({
    required String userId,
    required String cartItemId,
  });

  Future<Either<Failure, void>> updateItemQuantity({
    required String userId,
    required String cartItemId,
    required int newQuantity,
  });

  Future<Either<Failure, void>> clearCart(String userId);
}