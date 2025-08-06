import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/cart/domain/repositories/cart_repository.dart';

class UpdateCartItemQuantityUseCase implements UseCase<void, UpdateCartItemQuantityParams> {
  final CartRepository repository;
  UpdateCartItemQuantityUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(UpdateCartItemQuantityParams params) async {
    return await repository.updateItemQuantity(
      userId: params.userId,
      newQuantity: params.newQuantity, 
      cartItemId: '',
    );
  }
}
class UpdateCartItemQuantityParams extends Equatable {
  final String userId;
  final String productId;
  final int newQuantity;
  const UpdateCartItemQuantityParams({required this.userId, required this.productId, required this.newQuantity});
  @override
  List<Object> get props => [userId, productId, newQuantity];
}
