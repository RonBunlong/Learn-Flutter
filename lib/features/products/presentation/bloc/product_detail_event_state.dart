// You can create two separate files or combine them like this for simplicity.

// part of 'product_detail_bloc.dart';

// --- EVENTS ---
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

@immutable
abstract class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();
  @override
  List<Object> get props => [];
}

/// Event to fetch the details of a specific product.
class GetProductDetailRequested extends ProductDetailEvent {
  final String productId;
  const GetProductDetailRequested({required this.productId});
  @override
  List<Object> get props => [productId];
}

// --- STATE ---
@immutable
abstract class ProductDetailState extends Equatable {
  const ProductDetailState();
  @override
  List<Object> get props => [];
}

class ProductDetailInitial extends ProductDetailState {}

class ProductDetailLoading extends ProductDetailState {}

class ProductDetailLoaded extends ProductDetailState {
  final ProductEntity product;
  const ProductDetailLoaded({required this.product});
  @override
  List<Object> get props => [product];
}

class ProductDetailError extends ProductDetailState {
  final String message;
  const ProductDetailError({required this.message});
  @override
  List<Object> get props => [message];
}
