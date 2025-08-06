import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/cart/data/datasources/cart_remote_datasource.dart';
import 'package:vibebuy/features/cart/data/models/cart_item_model.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/domain/repositories/cart_repository.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;
  final Uuid uuid;

  CartRepositoryImpl({
    required this.remoteDataSource,
    required this.uuid,
  });

  @override
  Future<Either<Failure, CartItemEntity>> addToCart({
    required String userId,
    required ProductEntity product,
    Map<String, dynamic>? selectedVariant,
    required int quantity,
  }) async {
    try {
      final remoteItems = await remoteDataSource.getCartItems(userId);

      final existingItem = remoteItems.firstWhereOrNull((item) =>
          item.product.id == product.id &&
          const DeepCollectionEquality().equals(item.selectedVariant, selectedVariant));

      if (existingItem != null) {
        // --- FIX: If item exists, add the new quantity to the existing quantity ---
        final newQuantity = existingItem.quantity + quantity;
        await remoteDataSource.updateItemQuantity(
            userId, existingItem.id, newQuantity);
        return Right(existingItem.copyWith(quantity: newQuantity));
      } else {
        // --- FIX: If item is new, create it with the provided quantity ---
        final newItem = CartItemModel(
          id: uuid.v4(),
          product: product,
          quantity: quantity,
          selectedVariant: selectedVariant,
        );
        await remoteDataSource.addToCart(userId, newItem);
        return Right(newItem);
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<CartItemEntity>>> getCartItems(String userId) async {
    try {
      final items = await remoteDataSource.getCartItems(userId);
      return Right(items);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromCart({
    required String userId,
    required String cartItemId,
  }) async {
    try {
      await remoteDataSource.removeFromCart(userId, cartItemId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateItemQuantity({
    required String userId,
    required String cartItemId,
    required int newQuantity,
  }) async {
    try {
      if (newQuantity > 0) {
        await remoteDataSource.updateItemQuantity(userId, cartItemId, newQuantity);
      } else {
        await remoteDataSource.removeFromCart(userId, cartItemId);
      }
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> clearCart(String userId) async {
    try {
      await remoteDataSource.clearCart(userId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
