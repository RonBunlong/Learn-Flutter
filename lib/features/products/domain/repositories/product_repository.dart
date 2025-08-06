import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/products/domain/entities/category.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<ProductEntity>>> getAllProducts();
  Future<Either<Failure, ProductEntity>> getProductDetail(String productId);
  Future<Either<Failure, List<CategoryEntity>>> getCategories();
  Future<Either<Failure, List<ProductEntity>>> searchProducts(String query);
  Future<Either<Failure, List<ProductEntity>>> filterProductsByCategory(String categoryId);
}
