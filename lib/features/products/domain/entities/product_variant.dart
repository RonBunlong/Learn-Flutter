import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

@immutable
class ProductVariantEntity extends Equatable {
  final String id;
  final double price;
  final String? color;
  final String? size;
  final String? imageUrl;
  final int stock;

  const ProductVariantEntity({
    required this.id,
    required this.price,
    this.color,
    this.size,
    this.imageUrl,
    required this.stock,
  });

  @override
  List<Object?> get props => [id, price, color, size, imageUrl, stock];
}
