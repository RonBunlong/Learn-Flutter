import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Represents a product category in the domain layer.
@immutable
class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final String imageUrl;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  @override
  List<Object> get props => [id, name, imageUrl];
}
