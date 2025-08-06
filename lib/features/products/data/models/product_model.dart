import 'package:flutter/foundation.dart';
import 'package:vibebuy/features/products/data/models/product_variant_model.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

@immutable
class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.lowercasename,
    required super.price,
    required super.description,
    required super.imageUrl,
    required super.sellerName,
    required super.sellerId,
    required super.categoryId,
    required super.variants,
    required super.rating,
    required super.reviewCount,
  });

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    try {
      return ProductModel(
        id: id,
        name: map['name'] ?? 'No Name',
        lowercasename: map['lowercasename'] ?? (map['name'] as String? ?? '').toLowerCase(),
        price: (map['price'] as num?)?.toDouble() ?? 0.0,
        description: map['description'] ?? '',
        imageUrl: map['imageUrl'] ?? '',
        sellerName: map['sellerName'] ?? '',
        sellerId: map['sellerId'] ?? '',
        categoryId: map['categoryId'] ?? '',
        variants: (map['variants'] as List<dynamic>? ?? [])
            .map((variant) =>
                ProductVariantModel.fromMap(variant as Map<String, dynamic>))
            .toList(),
        rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: map['reviewCount'] ?? 0,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error creating ProductModel from map: $e');
        print('Problematic product map data: $map');
      }
      rethrow;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'lowercasename': lowercasename,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'sellerName': sellerName,
      'sellerId': sellerId,
      'categoryId': categoryId,
      'variants': variants.map((v) => (v as ProductVariantModel).toMap()).toList(),
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      lowercasename: entity.lowercasename,
      price: entity.price,
      description: entity.description,
      imageUrl: entity.imageUrl,
      sellerName: entity.sellerName,
      sellerId: entity.sellerId,
      categoryId: entity.categoryId,
      variants: entity.variants.map((v) => v is ProductVariantModel ? v : ProductVariantModel.fromEntity(v)).toList(),
      rating: entity.rating,
      reviewCount: entity.reviewCount,
    );
  }
}
