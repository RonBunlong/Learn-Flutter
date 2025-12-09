// part of 'checkout_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';

/// The base class for all checkout-related events.
@immutable
abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

class CheckoutStarted extends CheckoutEvent {
  final List<CartItemEntity> items;

  const CheckoutStarted({required this.items});

  @override
  List<Object> get props => [items];
}

class ShippingAddressSelected extends CheckoutEvent {
  final AddressEntity address;

  const ShippingAddressSelected({required this.address});

  @override
  List<Object> get props => [address];
}

class OrderPlaced extends CheckoutEvent {
  final String paymentMethod;

  const OrderPlaced({required this.paymentMethod});

  @override
  List<Object> get props => [paymentMethod];
}
