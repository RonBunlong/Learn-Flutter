import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/cart/domain/repositories/cart_repository.dart';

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
