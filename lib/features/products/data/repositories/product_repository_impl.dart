import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/network/network_info.dart';
import 'package:vibebuy/features/products/data/datasources/product_remote_datasource.dart';
import 'package:vibebuy/features/products/domain/entities/category.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';
import 'package:vibebuy/features/products/domain/repositories/product_repository.dart';

/// The concrete implementation of the [ProductRepository].
class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ProductEntity>>> filterProductsByCategory(String categoryId) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteProducts = await remoteDataSource.filterProductsByCategory(categoryId);
        return Right(remoteProducts);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(ServerFailure('No internet connection.'));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getAllProducts() async {
    if (await networkInfo.isConnected) {
      try {
        final remoteProducts = await remoteDataSource.getAllProducts();
        return Right(remoteProducts);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(ServerFailure('No internet connection.'));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductDetail(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteProduct = await remoteDataSource.getProductDetail(id);
        return Right(remoteProduct);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(ServerFailure('No internet connection.'));
    }
  }

  @override
  Future<Either<Failure, List<CategoryEntity>>> getCategories() async {
    if (await networkInfo.isConnected) {
      try {
        final remoteCategories = await remoteDataSource.getCategories();
        return Right(remoteCategories);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(ServerFailure('No internet connection.'));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> searchProducts(
      String query) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteProducts = await remoteDataSource.searchProducts(query);
        return Right(remoteProducts);
      } on ServerException catch (e) {
        return Left(ServerFailure(e.message));
      }
    } else {
      return const Left(ServerFailure('No internet connection.'));
    }
  }
}
