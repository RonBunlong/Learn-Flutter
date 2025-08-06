// part of 'favorite_bloc.dart';

// --- EVENTS ---
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

@immutable
abstract class FavoriteEvent extends Equatable {
  const FavoriteEvent();

  @override
  List<Object> get props => [];
}

class LoadFavorites extends FavoriteEvent {
  final String userId;
  const LoadFavorites({required this.userId});
  @override
  List<Object> get props => [userId];
}

class ToggleFavorite extends FavoriteEvent {
  final String userId;
  final ProductEntity product;

  const ToggleFavorite({required this.userId, required this.product});

  @override
  List<Object> get props => [userId, product];
}

// --- STATES ---
@immutable
abstract class FavoriteState extends Equatable {
  const FavoriteState();

  @override
  List<Object> get props => [];
}

class FavoriteInitial extends FavoriteState {}

class FavoriteLoading extends FavoriteState {}

class FavoriteLoaded extends FavoriteState {
  final List<ProductEntity> favoriteProducts;

  const FavoriteLoaded({this.favoriteProducts = const []});

  bool isFavorite(String productId) {
    return favoriteProducts.any((product) => product.id == productId);
  }

  @override
  List<Object> get props => [favoriteProducts];
}

class FavoriteError extends FavoriteState {
  final String message;

  const FavoriteError({required this.message});

  @override
  List<Object> get props => [message];
}
