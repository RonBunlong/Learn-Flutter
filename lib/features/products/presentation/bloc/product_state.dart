// part of 'product_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/features/products/domain/entities/category.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

/// The base class for all product-related states.
@immutable
abstract class ProductState extends Equatable {
  const ProductState();
  @override
  List<Object> get props => [];
}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductEntity> products;
  final List<CategoryEntity> categories;

  const ProductLoaded({required this.products, required this.categories});

  @override
  List<Object> get props => [products, categories];
}

class ProductError extends ProductState {
  final String message;
  const ProductError({required this.message});
  @override
  List<Object> get props => [message];
}

