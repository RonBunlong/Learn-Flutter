import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:vibebuy/features/products/domain/entities/product_variant.dart';

@immutable
class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String lowercasename;
  final double price;
  final String description;
  final String imageUrl;
  final String sellerName;
  final String sellerId;
  final String categoryId;
  final double rating;
  final int reviewCount;
  final List<ProductVariantEntity> variants;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.lowercasename,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.sellerName,
    required this.sellerId,
    required this.categoryId,
    required this.variants,
    required this.rating,
    required this.reviewCount,
  });

  double get highestPrice => variants.isNotEmpty
      ? variants.map((v) => v.price).reduce((a, b) => a > b ? a : b)
      : price;

  double get startingPrice => variants.isNotEmpty
      ? variants.map((v) => v.price).reduce((a, b) => a < b ? a : b)
      : price;

  @override
  List<Object?> get props => [
        id,
        name,
        lowercasename,
        price,
        description,
        imageUrl,
        sellerName,
        sellerId,
        categoryId,
        rating,
        reviewCount,
        variants,
      ];
}
