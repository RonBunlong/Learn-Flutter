import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/cart/domain/repositories/cart_repository.dart';

class RemoveFromCartUseCase implements UseCase<void, RemoveFromCartParams> {
  final CartRepository repository;
  RemoveFromCartUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(RemoveFromCartParams params) async {
    // FIX: Calling the correct 'removeFromCart' method from the repository interface
    return await repository.removeFromCart(
      userId: params.userId, 
      cartItemId: '',
    );
  }
}
class RemoveFromCartParams extends Equatable {
  final String userId;
  final String productId;
  const RemoveFromCartParams({required this.userId, required this.productId,});
  @override
  List<Object> get props => [userId, productId];
}
