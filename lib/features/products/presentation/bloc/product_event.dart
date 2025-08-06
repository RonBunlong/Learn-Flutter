// part of 'product_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// The base class for all product-related events.
@immutable
abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object> get props => [];
}

/// Event to fetch the initial list of all products.
class GetAllProductsRequested extends ProductEvent {}

/// Event to search for products based on a query string.
class SearchProductsRequested extends ProductEvent {
  final String query;
  const SearchProductsRequested(this.query);
  @override
  List<Object> get props => [query];
}

// class SearchProductsRequested extends ProductEvent {
//   final String query;
//   const SearchProductsRequested(this.query);
//   @override
//   List<Object> get props => [query];
// }

/// Event to filter products by a specific category ID.
class FilterProductsByCategory extends ProductEvent {
  final String categoryId;
  const FilterProductsByCategory(this.categoryId);
  @override
  List<Object> get props => [categoryId];
}
