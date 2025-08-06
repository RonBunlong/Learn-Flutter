import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/domain/repositories/product_repository.dart';

class GetAllProductsUseCase implements UseCase<List<ProductEntity>, NoParams> {
  final ProductRepository repository;

  GetAllProductsUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(NoParams params) async {
    return await repository.getAllProducts();
  }
}
