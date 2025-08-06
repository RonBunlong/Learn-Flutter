import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/domain/repositories/product_repository.dart';

/// Use case for searching for products.
class SearchProductsUseCase implements UseCase<List<ProductEntity>, SearchProductsParams> {
  final ProductRepository repository;

  SearchProductsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(SearchProductsParams params) async {
    return await repository.searchProducts(params.query);
  }
}

/// Parameters required for the [SearchProductsUseCase].
class SearchProductsParams extends Equatable {
  final String query;

  const SearchProductsParams({required this.query});

  @override
  List<Object> get props => [query];
}
