import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/features/products/data/models/category_model.dart';
import 'package:vibebuy/features/products/data/models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getAllProducts();
  Future<ProductModel> getProductDetail(String id);
  Future<List<ProductModel>> searchProducts(String query);
  Future<List<CategoryModel>> getCategories();
  Future<List<ProductModel>> filterProductsByCategory(String categoryId);
}

// The concrete implementation that communicates with Firestore.
class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final FirebaseFirestore firestore;

  ProductRemoteDataSourceImpl({required this.firestore});


  @override
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final snapshot = await firestore.collection('products').get();
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch products from Firestore.');
    }
  }

  @override
  Future<ProductModel> getProductDetail(String id) async {
    try {
      final doc = await firestore.collection('products').doc(id).get();
      if (!doc.exists) {
        throw ServerException('Product not found.');
      }
      return ProductModel.fromMap(doc.id, doc.data()!);
    } catch (e) {
      throw ServerException('Failed to fetch product detail.');
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final snapshot = await firestore.collection('categories').get();
      return snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch categories.');
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    if (query.isEmpty) return [];
    try {
      final snapshot = await firestore
          .collection('products')
          .where('name_lowercase', isGreaterThanOrEqualTo: query.toLowerCase())
          .where('name_lowercase',
              isLessThanOrEqualTo: '${query.toLowerCase()}\uf8ff')
          .get();
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw ServerException('Failed to search products.');
    }
  }
  
  @override
  Future<List<ProductModel>> filterProductsByCategory(String categoryId) async {
    try {
      final snapshot = await firestore
          .collection('products')
          .where('categoryId', isEqualTo: categoryId)
          .get();
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch products for this category.');
    }
  }
}
