import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

/// The abstract repository for handling favorite products.
abstract class FavoriteRepository {
  /// Gets a list of all favorite products for a given user.
  Future<Either<Failure, List<ProductEntity>>> getFavorites(String userId);

  /// Adds a product to the user's favorites.
  Future<Either<Failure, void>> addFavorite(String userId, ProductEntity product);

  /// Removes a product from the user's favorites.
  Future<Either<Failure, void>> removeFavorite(String userId, String productId);
}
