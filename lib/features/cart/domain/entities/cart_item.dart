import 'package:equatable/equatable.dart';
import 'package:vibebuy/features/products/domain/entities/product.dart';

/// Represents a single item in the shopping cart in the domain layer.
class CartItemEntity extends Equatable {
  final String id;
  final ProductEntity product;
  final int quantity;
  final Map<String, dynamic>? selectedVariant;

  const CartItemEntity({
    required this.id,
    required this.product,
    required this.quantity,
    this.selectedVariant,
  });

  double get price {
    if (selectedVariant != null && selectedVariant!['price'] != null) {
      return (selectedVariant!['price'] as num).toDouble();
    }
    return product.price;
  }

  @override
  List<Object?> get props => [id, product, quantity, selectedVariant];

  CartItemEntity copyWith({
    String? id,
    ProductEntity? product,
    int? quantity,
    Map<String, dynamic>? selectedVariant,
  }) {
    return CartItemEntity(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      selectedVariant: selectedVariant ?? this.selectedVariant,
    );
  }
}
