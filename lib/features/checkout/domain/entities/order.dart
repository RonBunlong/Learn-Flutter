import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';

/// Represents a customer's order in the domain layer.
@immutable
class OrderEntity extends Equatable {
  final String id;
  final String userId;
  final List<CartItemEntity> items;
  final AddressEntity shippingAddress;
  final double subtotal;
  final double shippingCost;
  final double total;
  final String status;
  final DateTime createdAt;
  final String paymentMethod;
  final bool isPaid;

  const OrderEntity({
    required this.id,
    required this.userId,
    required this.items,
    required this.shippingAddress,
    required this.subtotal,
    required this.shippingCost,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.paymentMethod,
    required this.isPaid,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        items,
        shippingAddress,
        subtotal,
        shippingCost,
        total,
        status,
        createdAt,
        paymentMethod,
        isPaid,
      ];
}
