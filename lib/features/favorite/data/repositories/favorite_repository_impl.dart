import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/favorite/data/datasources/favorite_remote_datasource.dart';
import 'package:vibebuy/features/favorite/domain/repositories/favorite_repository.dart';
import 'package:vibebuy/features/products/data/models/product_model.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteRemoteDataSource remoteDataSource;

  FavoriteRepositoryImpl({required this.remoteDataSource});


  @override
  Future<Either<Failure, void>> addFavorite(String userId, ProductEntity product) async {
    try {
      final productModel = ProductModel(
        id: product.id,
        name: product.name,
        lowercasename: product.lowercasename,
        description: product.description,
        price: product.price,
        imageUrl: product.imageUrl,
        sellerName: product.sellerName,
        sellerId: product.sellerId,
        categoryId: product.categoryId,
        variants: product.variants,
        rating: product.rating,
        reviewCount: product.reviewCount,
      );
      await remoteDataSource.addFavorite(userId, productModel);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getFavorites(String userId) async {
    try {
      final favorites = await remoteDataSource.getFavorites(userId);
      return Right(favorites);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  // ignore: override_on_non_overriding_member
  Future<Either<Failure, bool>> isFavorite(String productId, String userId) async {
    try {
      final favorites = await remoteDataSource.getFavorites(userId);
      final isFav = favorites.any((p) => p.id == productId);
      return Right(isFav);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeFavorite(String userId, String productId) async {
    try {
      await remoteDataSource.removeFavorite(userId, productId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
