// part of 'cart_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';

@immutable
abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartItemAddedSuccess extends CartState {
  const CartItemAddedSuccess();
}

class CartLoaded extends CartState {
  final List<CartItemEntity> items;
  final Set<String> selectedCartItemIds;

  const CartLoaded({
    required this.items,
    this.selectedCartItemIds = const {},
  });

  Map<String, List<CartItemEntity>> get itemsBySeller {
    final groups = <String, List<CartItemEntity>>{};
    for (final item in items) {
      (groups[item.product.sellerName] ??= []).add(item);
    }
    return groups;
  }

  List<CartItemEntity> get selectedItems {
    return items.where((item) => selectedCartItemIds.contains(item.id)).toList();
  }

  double get selectedItemsSubtotal {
    return selectedItems.fold(
        0.0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  bool get isAllSelected =>
      items.isNotEmpty && selectedCartItemIds.length == items.length;

  CartLoaded copyWith({
    List<CartItemEntity>? items,
    Set<String>? selectedCartItemIds,
  }) {
    return CartLoaded(
      items: items ?? this.items,
      selectedCartItemIds: selectedCartItemIds ?? this.selectedCartItemIds,
    );
  }

  @override
  List<Object> get props => [items, selectedCartItemIds];
}

class CartError extends CartState {
  final String message;
  const CartError(this.message);

  @override
  List<Object> get props => [message];
}