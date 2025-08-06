import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/favorite/domain/repositories/favorite_repository.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

// --- Use Cases ---

class GetFavoritesUseCase implements UseCase<List<ProductEntity>, String> {
  final FavoriteRepository repository;
  GetFavoritesUseCase(this.repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(String userId) async {
    return await repository.getFavorites(userId);
  }
}

class AddFavoriteUseCase implements UseCase<void, AddFavoriteParams> {
  final FavoriteRepository repository;
  AddFavoriteUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(AddFavoriteParams params) async {
    return await repository.addFavorite(params.userId, params.product);
  }
}

class RemoveFavoriteUseCase implements UseCase<void, RemoveFavoriteParams> {
  final FavoriteRepository repository;
  RemoveFavoriteUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(RemoveFavoriteParams params) async {
    return await repository.removeFavorite(params.userId, params.productId);
  }
}


// --- Params Objects ---
class GetFavoritesParams extends Equatable {
  final String userId;

  const GetFavoritesParams({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class AddFavoriteParams extends Equatable {
  final String userId;
  final ProductEntity product;

  const AddFavoriteParams({required this.userId, required this.product});

  @override
  List<Object?> get props => [userId, product];
}

class RemoveFavoriteParams extends Equatable {
  final String userId;
  final String productId;

  const RemoveFavoriteParams({required this.userId, required this.productId});

  @override
  List<Object?> get props => [userId, productId];
}
