import 'package:vibebuy/features/products/domain/entities/category.dart';

/// The data model for a category, which extends the [CategoryEntity].
class CategoryModel extends CategoryEntity {
  const CategoryModel({
    required super.id,
    required super.name,
    required super.imageUrl,
  });

  /// Creates a [CategoryModel] from a JSON map.
  factory CategoryModel.fromMap(String id, Map<String, dynamic> map) {
    return CategoryModel(
      id: id,
      name: map['name'],
      imageUrl: map['imageUrl'],
    );
  }

  /// Converts this [CategoryModel] to a JSON map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
    };
  }
}
