import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/features/cart/data/models/cart_item_model.dart';

abstract class CartRemoteDataSource {
  Future<List<CartItemModel>> getCartItems(String userId);
  Future<CartItemModel> addToCart(String userId, CartItemModel item);
  Future<void> removeFromCart(String userId, String cartItemId);
  Future<void> updateItemQuantity(
      String userId, String cartItemId, int newQuantity);
  Future<void> clearCart(String userId);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final FirebaseFirestore firestore;

  CartRemoteDataSourceImpl({required this.firestore});
  

  CollectionReference _cartCollection(String userId) =>
      firestore.collection('users').doc(userId).collection('cart');

  @override
  Future<CartItemModel> addToCart(String userId, CartItemModel item) async {
    try {
      await _cartCollection(userId).doc(item.id).set(item.toMap());
      return item;
    } catch (e) {
      throw ServerException('Failed to add item to cart.');
    }
  }

  @override
  Future<void> clearCart(String userId) async {
    try {
      final snapshot = await _cartCollection(userId).get();
      final batch = firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw ServerException('Failed to clear cart.');
    }
  }

  @override
  Future<List<CartItemModel>> getCartItems(String userId) async {
    try {
      final snapshot = await _cartCollection(userId).get();
      
      final List<CartItemModel> items = [];
      for (final doc in snapshot.docs) {
        items.add(CartItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id));
      }
      return items;

    } catch (e) {
      if (kDebugMode) {
        print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
        print('[DataSource] FAILED TO PARSE CART. ERROR: $e');
        print('!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!');
      }
      throw ServerException('A cart item could not be loaded. Please check data integrity.');
    }
  }

  @override
  Future<void> removeFromCart(String userId, String cartItemId) async {
    try {
      await _cartCollection(userId).doc(cartItemId).delete();
    } catch (e) {
      throw ServerException('Failed to remove item from cart.');
    }
  }

  @override
  Future<void> updateItemQuantity(
      String userId, String cartItemId, int newQuantity) async {
    try {
      await _cartCollection(userId)
          .doc(cartItemId)
          .update({'quantity': newQuantity});
    } catch (e) {
      throw ServerException('Failed to update item quantity.');
    }
  }
}


