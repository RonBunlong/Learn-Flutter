import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:vibebuy/features/cart/data/models/cart_item_model.dart';
import 'package:vibebuy/features/checkout/data/models/address_model.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.userId,
    required super.items,
    required super.shippingAddress,
    required super.subtotal,
    required super.shippingCost,
    required super.total,
    required super.status,
    required super.createdAt,
    required super.paymentMethod,
    required super.isPaid,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    try {
      return OrderModel(
        id: id,
        userId: map['userId'] ?? '',
        items: (map['items'] as List<dynamic>? ?? []).map((itemMap) {
          final castedMap = itemMap as Map<String, dynamic>;
          final cartItemId = castedMap['id'] as String? ?? const Uuid().v4();

          return CartItemModel.fromMap(castedMap, cartItemId);
        }).toList(),
        shippingAddress: map['shippingAddress'] != null
            ? AddressModel.fromMap(
                map['shippingAddress'] as Map<String, dynamic>,
                map['shippingAddress']['id'] ?? '',
              )
            : const AddressModel(
                id: '',
                fullName: '',
                addressLine1: '',
                city: '',
                state: '',
                postalCode: '',
                country: '',
                phoneNumber: ''),
        subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0.0,
        shippingCost: (map['shippingCost'] as num?)?.toDouble() ?? 0.0,
        total: (map['total'] as num?)?.toDouble() ?? 0.0,
        status: map['status'] ?? 'Unknown',
        createdAt: (map['createdAt'] is Timestamp)
            ? (map['createdAt'] as Timestamp).toDate()
            : DateTime.tryParse(map['createdAt'] as String? ?? '') ??
                DateTime.now(), paymentMethod: '', isPaid: false,
      );
    } catch (e) {
      if (kDebugMode) {
        print(
            '[OrderModel] FAILED TO CONVERT DOCUMENT: $id. ERROR: $e. DATA: $map');
      }
      rethrow;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items.map((item) => (item as CartItemModel).toMap()).toList(),
      'shippingAddress': (shippingAddress as AddressModel).toMap(),
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'total': total,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
