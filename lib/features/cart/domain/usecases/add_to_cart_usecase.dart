import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/domain/repositories/cart_repository.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

class AddToCartUseCase implements UseCase<CartItemEntity, AddToCartParams> {
  final CartRepository repository;
  AddToCartUseCase(this.repository);

  @override
  Future<Either<Failure, CartItemEntity>> call(AddToCartParams params) async {
    return await repository.addToCart(
      userId: params.userId,
      product: params.product,
      selectedVariant: params.selectedVariant,
      quantity: params.quantity,
    );
  }
}

class AddToCartParams extends Equatable {
  final String userId;
  final ProductEntity product;
  final Map<String, dynamic>? selectedVariant;
  final int quantity;

  const AddToCartParams({
    required this.userId,
    required this.product,
    this.selectedVariant,
    required this.quantity,
  });

  @override
  List<Object?> get props => [userId, product, selectedVariant];
}