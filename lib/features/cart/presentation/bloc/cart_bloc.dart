import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/cart/domain/usecases/add_to_cart_usecase.dart';
import 'package:vibebuy/features/cart/domain/usecases/clear_cart_usecase.dart';
import 'package:vibebuy/features/cart/domain/usecases/get_cart_items_usecase.dart'
    hide AddToCartUseCase, ClearCartUseCase, AddToCartParams, ClearCartParams;
import 'package:vibebuy/features/cart/presentation/bloc/cart_event.dart';
import 'package:vibebuy/features/cart/presentation/bloc/cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final GetCartItemsUseCase _getCartItemsUseCase;
  final AddToCartUseCase _addToCartUseCase;
  final RemoveFromCartUseCase _removeFromCartUseCase;
  final UpdateCartItemQuantityUseCase _updateCartItemQuantityUseCase;
  final ClearCartUseCase _clearCartUseCase;
  late final StreamSubscription _authSubscription;

  CartBloc({
    required GetCartItemsUseCase getCartItemsUseCase,
    required AddToCartUseCase addToCartUseCase,
    required RemoveFromCartUseCase removeFromCartUseCase,
    required UpdateCartItemQuantityUseCase updateCartItemQuantityUseCase,
    required ClearCartUseCase clearCartUseCase,
    required AuthBloc authBloc,
  })  : _getCartItemsUseCase = getCartItemsUseCase,
        _addToCartUseCase = addToCartUseCase,
        _removeFromCartUseCase = removeFromCartUseCase,
        _updateCartItemQuantityUseCase = updateCartItemQuantityUseCase,
        _clearCartUseCase = clearCartUseCase,
        super(CartInitial()) {
    on<LoadCart>(_onLoadCart);
    on<AddItemToCart>(_onAddItemToCart);
    on<RemoveItemFromCart>(_onRemoveItemFromCart);
    on<UpdateItemQuantity>(_onUpdateItemQuantity);
    on<ClearCart>(_onClearCart);
    on<RemovePurchasedItems>(_onRemovePurchasedItems);
    on<ToggleItemSelection>(_onToggleItemSelection);
    on<ToggleSellerSelection>(_onToggleSellerSelection);
    on<ToggleAllSelection>(_onToggleAllSelection);

    
  }

  @override
  Future<void> close() {
    _authSubscription.cancel();
    return super.close();
  }

  Future<void> _onLoadCart(LoadCart event, Emitter<CartState> emit) async {
    emit(CartLoading());
    final result = await _getCartItemsUseCase(GetCartItemsParams(userId: event.userId));
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (items) => emit(CartLoaded(items: items)),
    );
  }

  Future<void> _onAddItemToCart(AddItemToCart event, Emitter<CartState> emit) async {
    final result = await _addToCartUseCase(AddToCartParams(
      userId: event.userId,
      product: event.product,
      selectedVariant: event.selectedVariant,
      quantity: event.quantity,
    ));
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) => add(LoadCart(userId: event.userId)),
    );
  }

  Future<void> _onRemoveItemFromCart(RemoveItemFromCart event, Emitter<CartState> emit) async {
    final currentState = state;
    if (currentState is! CartLoaded) return;
    final result = await _removeFromCartUseCase(RemoveFromCartParams(userId: event.userId, cartItemId: event.cartItemId, productId: ''));
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) {
        final updatedItems = List<CartItemEntity>.from(currentState.items)..removeWhere((item) => item.id == event.cartItemId);
        emit(currentState.copyWith(items: updatedItems));
      },
    );
  }
  
  /// --- THIS IS THE KEY FIX ---
  /// This handler removes only the purchased items from the state.
  Future<void> _onRemovePurchasedItems(RemovePurchasedItems event, Emitter<CartState> emit) async {
    final currentState = state;
    if (currentState is! CartLoaded) return;

    try {
      // Perform all database writes concurrently for efficiency.
      await Future.wait(event.purchasedItems.map((item) =>
        _removeFromCartUseCase(
          RemoveFromCartParams(userId: event.userId, cartItemId: item.id, productId: ''),
        )
      ));

      // Update the local state optimistically to prevent crashes.
      final purchasedItemIds = event.purchasedItems.map((item) => item.id).toSet();
      final updatedItems = currentState.items.where((item) => !purchasedItemIds.contains(item.id)).toList();
      final updatedSelection = Set<String>.from(currentState.selectedCartItemIds)..removeAll(purchasedItemIds);

      emit(currentState.copyWith(
        items: updatedItems,
        selectedCartItemIds: updatedSelection,
      ));
    } catch (e) {
      emit(const CartError('Failed to update cart after purchase.'));
    }
  }

  Future<void> _onUpdateItemQuantity(UpdateItemQuantity event, Emitter<CartState> emit) async {
    final currentState = state;
    if (currentState is! CartLoaded) return;
    final result = await _updateCartItemQuantityUseCase(UpdateCartItemQuantityParams(userId: event.userId, cartItemId: event.cartItemId, newQuantity: event.newQuantity));
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) {
        final updatedItems = currentState.items.map((item) {
          if (item.id == event.cartItemId) {
            return item.copyWith(quantity: event.newQuantity);
          }
          return item;
        }).toList();
        emit(currentState.copyWith(items: updatedItems));
      },
    );
  }

  Future<void> _onClearCart(ClearCart event, Emitter<CartState> emit) async {
    final result = await _clearCartUseCase(ClearCartParams(userId: event.userId));
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) => emit(const CartLoaded(items: [], selectedCartItemIds: {})),
    );
  }

  void _onToggleItemSelection(ToggleItemSelection event, Emitter<CartState> emit) {
    if (state is CartLoaded) {
      final currentState = state as CartLoaded;
      final updatedSelection = Set<String>.from(currentState.selectedCartItemIds);
      if (updatedSelection.contains(event.cartItemId)) {
        updatedSelection.remove(event.cartItemId);
      } else {
        updatedSelection.add(event.cartItemId);
      }
      emit(currentState.copyWith(selectedCartItemIds: updatedSelection));
    }
  }

  void _onToggleSellerSelection(ToggleSellerSelection event, Emitter<CartState> emit) {
    if (state is CartLoaded) {
      final currentState = state as CartLoaded;
      final updatedSelection = Set<String>.from(currentState.selectedCartItemIds);
      final sellerItemIds = currentState.items.where((item) => item.product.sellerId == event.sellerId).map((item) => item.id).toSet();
      final areAllSelected = sellerItemIds.every(updatedSelection.contains);
      if (areAllSelected) {
        updatedSelection.removeAll(sellerItemIds);
      } else {
        updatedSelection.addAll(sellerItemIds);
      }
      emit(currentState.copyWith(selectedCartItemIds: updatedSelection));
    }
  }

  void _onToggleAllSelection(ToggleAllSelection event, Emitter<CartState> emit) {
    if (state is CartLoaded) {
      final currentState = state as CartLoaded;
      if (currentState.isAllSelected) {
        emit(currentState.copyWith(selectedCartItemIds: {}));
      } else {
        final allIds = currentState.items.map((item) => item.id).toSet();
        emit(currentState.copyWith(selectedCartItemIds: allIds));
      }
    }
  }
}

