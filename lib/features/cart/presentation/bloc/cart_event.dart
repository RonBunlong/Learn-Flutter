import 'package:equatable/equatable.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart' show CartItemEntity;
import 'package:vibebuy/features/products/domain/entities/product.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

/// Event to load all items from the user's cart.
class LoadCart extends CartEvent {
  final String userId;
  const LoadCart({required this.userId});

  @override
  List<Object> get props => [userId];
}

/// Event to add a product (and its chosen quantity/variant) to the cart.
class AddItemToCart extends CartEvent {
  final String userId;
  final ProductEntity product;
  final Map<String, dynamic>? selectedVariant;
  final int quantity;

  const AddItemToCart({
    required this.userId,
    required this.product,
    this.selectedVariant,
    this.quantity = 1,
  });

  @override
  List<Object?> get props => [userId, product, selectedVariant, quantity];
}

/// Event to remove a single item from the cart using its unique ID.
class RemoveItemFromCart extends CartEvent {
  final String userId;
  final String cartItemId;
  const RemoveItemFromCart({required this.userId, required this.cartItemId});

  @override
  List<Object> get props => [userId, cartItemId];
}

/// Event to update the quantity of a specific item in the cart.
class UpdateItemQuantity extends CartEvent {
  final String userId;
  final String cartItemId;
  final int newQuantity;
  const UpdateItemQuantity({required this.userId, required this.cartItemId, required this.newQuantity});

  @override
  List<Object> get props => [userId, cartItemId, newQuantity];
}

/// --- THIS IS THE KEY EVENT ---
/// Event to remove only the items that were successfully purchased.
class RemovePurchasedItems extends CartEvent {
  final String userId;
  final List<CartItemEntity> purchasedItems;

  const RemovePurchasedItems({required this.userId, required this.purchasedItems});

  @override
  List<Object> get props => [userId, purchasedItems];
}

/// Event to completely clear all items from the user's cart.
class ClearCart extends CartEvent {
  final String userId;
  const ClearCart({required this.userId});
  
  @override
  List<Object> get props => [userId];
}

/// Event to toggle the selection state of a single cart item.
class ToggleItemSelection extends CartEvent {
  final String cartItemId;
  const ToggleItemSelection(this.cartItemId);
  
  @override
  List<Object> get props => [cartItemId];
}

/// Event to toggle the selection state of all items from a specific seller.
class ToggleSellerSelection extends CartEvent {
  final String sellerId;
  const ToggleSellerSelection(this.sellerId);
  
  @override
  List<Object> get props => [sellerId];
}

/// Event to toggle the selection state of all items in the cart.
class ToggleAllSelection extends CartEvent {
  const ToggleAllSelection();
}
