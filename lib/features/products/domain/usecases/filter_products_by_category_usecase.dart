import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/domain/repositories/product_repository.dart';

class FilterProductsByCategoryUseCase implements UseCase<List<ProductEntity>, FilterProductsByCategoryParams> {
  final ProductRepository repository;

  FilterProductsByCategoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(FilterProductsByCategoryParams params) async {
    return await repository.filterProductsByCategory(params.categoryId);
  }
}

class FilterProductsByCategoryParams extends Equatable {
  final String categoryId;

  const FilterProductsByCategoryParams({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}
