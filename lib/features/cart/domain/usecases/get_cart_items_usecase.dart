import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/domain/repositories/cart_repository.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

class GetCartItemsUseCase implements UseCase<List<CartItemEntity>, GetCartItemsParams> {
  final CartRepository repository;
  GetCartItemsUseCase(this.repository);

  @override
  Future<Either<Failure, List<CartItemEntity>>> call(GetCartItemsParams params) async {
    return await repository.getCartItems(params.userId);
  }
}

class GetCartItemsParams extends Equatable {
  final String userId;
  const GetCartItemsParams({required this.userId});
  @override
  List<Object> get props => [userId];
}


// --- AddToCartUseCase ---
class AddToCartUseCase implements UseCase<void, AddToCartParams> {
  final CartRepository repository;
  AddToCartUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(AddToCartParams params) async {
    return await repository.addToCart(
      userId: params.userId,
      product: params.product,
      selectedVariant: params.selectedVariant, quantity: 1,
    );
  }
}

class AddToCartParams extends Equatable {
  final String userId;
  final ProductEntity product;
  final Map<String, dynamic>? selectedVariant;

  const AddToCartParams({
    required this.userId,
    required this.product,
    this.selectedVariant,
  });

  @override
  List<Object?> get props => [userId, product, selectedVariant];
}


// --- RemoveFromCartUseCase ---
class RemoveFromCartUseCase implements UseCase<void, RemoveFromCartParams> {
  final CartRepository repository;
  RemoveFromCartUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(RemoveFromCartParams params) async {
    return await repository.removeFromCart(
      userId: params.userId,
      cartItemId: params.cartItemId,
    );
  }
}

class RemoveFromCartParams extends Equatable {
  final String userId;
  final String cartItemId; // FIX: Standardize on using cartItemId

  const RemoveFromCartParams({required this.userId, required this.cartItemId, required String productId});
  @override
  List<Object> get props => [userId, cartItemId];
}


// --- UpdateCartItemQuantityUseCase ---
class UpdateCartItemQuantityUseCase implements UseCase<void, UpdateCartItemQuantityParams> {
  final CartRepository repository;
  UpdateCartItemQuantityUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(UpdateCartItemQuantityParams params) async {
    return await repository.updateItemQuantity(
      userId: params.userId,
      cartItemId: params.cartItemId,
      newQuantity: params.newQuantity,
    );
  }
}

class UpdateCartItemQuantityParams extends Equatable {
  final String userId;
  final String cartItemId; // FIX: Standardize on using cartItemId
  final int newQuantity;

  const UpdateCartItemQuantityParams({
    required this.userId,
    required this.cartItemId,
    required this.newQuantity,
  });

  @override
  List<Object> get props => [userId, cartItemId, newQuantity];
}


// --- ClearCartUseCase ---
class ClearCartUseCase implements UseCase<void, ClearCartParams> {
  final CartRepository repository;
  ClearCartUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ClearCartParams params) async {
    return await repository.clearCart(params.userId);
  }
}

class ClearCartParams extends Equatable {
  final String userId;
  const ClearCartParams({required this.userId});
  @override
  List<Object> get props => [userId];
}
