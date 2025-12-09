import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // Import for kDebugMode
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/features/checkout/data/models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<OrderModel> createOrder(OrderModel order);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final FirebaseFirestore firestore;

  OrderRemoteDataSourceImpl({required this.firestore});

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    try {
       final docRef = firestore.collection('users').doc(order.userId).collection('orders').doc();
      final finalOrder = OrderModel(
        id: docRef.id,
        userId: order.userId,
        items: order.items,
        shippingAddress: order.shippingAddress,
        subtotal: order.subtotal,
        shippingCost: order.shippingCost,
        total: order.total,
        status: order.status,
        createdAt: order.createdAt, paymentMethod: '', isPaid: false,
      );

      await docRef.set(finalOrder.toMap());
      
      return finalOrder;
    } catch (e) {
      // THE FIX: Print the actual error from Firestore to the debug console.
      if (kDebugMode) {
        print('>>> Firestore Error: ${e.toString()}');
      }
      throw ServerException('Failed to create order in Firestore.');
    }
  }
}
