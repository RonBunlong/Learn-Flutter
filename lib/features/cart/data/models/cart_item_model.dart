import 'package:flutter/foundation.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/products/data/models/product_model.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.id,
    required super.product,
    required super.quantity,
    super.selectedVariant,
  });

  factory CartItemModel.fromMap(Map<String, dynamic> map, String id) {
    try {
      if (map['product'] == null) {
        throw FormatException("Product data is missing in cart item: $id");
      }
      final productMap = map['product'] as Map<String, dynamic>;
      
      final productId = productMap['id'] as String?;
      if (productId == null) {
        throw FormatException("Product ID is missing in cart item's product data: $id");
      }

      return CartItemModel(
        id: id,
        product: ProductModel.fromMap(productId, productMap),
        quantity: map['quantity'] ?? 1,
        selectedVariant: map['selectedVariant'] != null
            ? Map<String, dynamic>.from(map['selectedVariant'])
            : null,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error creating CartItemModel from map: $e');
        print('Problematic map data: $map');
      }
      rethrow;
    }
  }

  Map<String, dynamic> toMap() {
    final productMap = product is ProductModel
        ? (product as ProductModel).toMap()
        : ProductModel.fromEntity(product).toMap();

    return {
      'product': productMap,
      'quantity': quantity,
      'selectedVariant': selectedVariant,
    };
  }
}
