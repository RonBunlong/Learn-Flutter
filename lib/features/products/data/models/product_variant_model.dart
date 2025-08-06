import 'package:flutter/foundation.dart';
import 'package:vibebuy/features/products/domain/entities/product_variant.dart';

class ProductVariantModel extends ProductVariantEntity {
  const ProductVariantModel({
    required super.id,
    required super.price,
    super.color,
    super.size,
    super.imageUrl,
    required super.stock,
  });

  factory ProductVariantModel.fromMap(Map<String, dynamic> map) {
    try {
      return ProductVariantModel(
        id: map['id'] as String,
        price: (map['price'] as num?)?.toDouble() ?? 0.0,
        color: map['color'] as String?,
        size: map['size'] as String?,
        imageUrl: map['imageUrl'] as String?,
        stock: (map['stock'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error creating ProductVariantModel from map: $e');
        print('Problematic variant map data: $map');
      }
      rethrow;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'price': price,
      'color': color,
      'size': size,
      'imageUrl': imageUrl,
      'stock': stock,
    };
  }

  factory ProductVariantModel.fromEntity(ProductVariantEntity entity) {
    return ProductVariantModel(
      id: entity.id,
      price: entity.price,
      color: entity.color,
      size: entity.size,
      imageUrl: entity.imageUrl,
      stock: entity.stock,
    );
  }
}
