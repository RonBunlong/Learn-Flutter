import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/features/products/data/models/product_model.dart';

/// Abstract interface for the favorite local data source.
abstract class FavoriteRemoteDataSource {
  Future<List<ProductModel>> getFavorites(String userId);
  Future<void> addFavorite(String userId, ProductModel product);
  Future<void> removeFavorite(String userId, String productId);
}

class FavoriteRemoteDataSourceImpl implements FavoriteRemoteDataSource {
  final FirebaseFirestore firestore;

  FavoriteRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<ProductModel>> getFavorites(String userId) async {
    try {
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .get();
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch favorites.');
    }
  }

  @override
  Future<void> addFavorite(String userId, ProductModel product) async {
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(product.id)
          .set(product.toMap());
    } catch (e) {
      throw ServerException('Failed to add favorite.');
    }
  }

  @override
  Future<void> removeFavorite(String userId, String productId) async {
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(productId)
          .delete();
    } catch (e) {
      throw ServerException('Failed to remove favorite.');
    }
  }
}
