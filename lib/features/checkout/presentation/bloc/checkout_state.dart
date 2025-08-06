// part of 'checkout_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';

/// The base class for all checkout-related states.
@immutable
abstract class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

/// The initial state of the checkout flow.
class CheckoutInitial extends CheckoutState {}

/// The main state of the checkout process, containing all necessary data.
class CheckoutInProgress extends CheckoutState {
  final List<CartItemEntity> items;
  final AddressEntity? selectedAddress;
  // TODO: Add a list of available addresses for the user to choose from.
  // final List<AddressEntity> availableAddresses;

  const CheckoutInProgress({
    required this.items,
    this.selectedAddress,
    // this.availableAddresses = const [],
  });

  /// Calculates the subtotal of all items in the cart.
  double get subtotal => items.fold(0, (total, current) => total + (current.product.price * current.quantity));
  
  /// A placeholder for shipping cost calculation.
  double get shippingCost => 5.00;

  /// Calculates the final total.
  double get total => subtotal + shippingCost;

  @override
  List<Object?> get props => [items, selectedAddress, subtotal, shippingCost, total];
}

/// The state when the order is being placed.
class CheckoutLoading extends CheckoutState {}

/// The state when the order has been successfully placed.
/// It contains the confirmed [order].
class CheckoutSuccess extends CheckoutState {
  final OrderEntity order;

  const CheckoutSuccess({required this.order});

  @override
  List<Object> get props => [order];
}

/// The state when an error occurs during the checkout process.
class CheckoutFailure extends CheckoutState {
  final String message;

  const CheckoutFailure({required this.message});

  @override
  List<Object> get props => [message];
}
