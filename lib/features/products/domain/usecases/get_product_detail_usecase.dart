import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/domain/repositories/product_repository.dart';

class GetProductDetailUseCase implements UseCase<ProductEntity, GetProductDetailParams> {
  final ProductRepository repository;

  GetProductDetailUseCase(this.repository);

  @override
  Future<Either<Failure, ProductEntity>> call(GetProductDetailParams params) async {
    return await repository.getProductDetail(params.productId);
  }
}

class GetProductDetailParams extends Equatable {
  final String productId;

  const GetProductDetailParams({required this.productId});

  @override
  List<Object?> get props => [productId];
}
