import 'package:bloc/bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/cart/domain/entities/cart_item.dart';
import 'package:vibebuy/features/checkout/domain/usecases/place_order_usecase.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final PlaceOrderUseCase _placeOrderUseCase;
  final AuthBloc authBloc;

  CheckoutBloc({
    required PlaceOrderUseCase placeOrderUseCase,
    required AuthBloc authBloc,
  })  : _placeOrderUseCase = placeOrderUseCase,
        authBloc = authBloc,
        super(CheckoutInitial()) {
    on<CheckoutStarted>(_onCheckoutStarted);
    on<ShippingAddressSelected>(_onShippingAddressSelected);
    on<OrderPlaced>(_onOrderPlaced);
  }

  void _onCheckoutStarted(CheckoutStarted event, Emitter<CheckoutState> emit) {
    emit(CheckoutInProgress(items: event.items));
  }

  void _onShippingAddressSelected(
      ShippingAddressSelected event, Emitter<CheckoutState> emit) {
    if (state is CheckoutInProgress) {
      final currentState = state as CheckoutInProgress;
      emit(CheckoutInProgress(
        items: currentState.items,
        selectedAddress: event.address,
      ));
    }
  }

  Future<void> _onOrderPlaced(
      OrderPlaced event, Emitter<CheckoutState> emit) async {
    final currentState = state;
    if (currentState is CheckoutInProgress) {
      if (currentState.selectedAddress == null) {
        emit(const CheckoutFailure(message: "Please select a shipping address"));
        return;
      }

      emit(CheckoutLoading());

      // 1. Calculate Totals
      final subtotal = _calculateSubtotal(currentState.items);
      const shippingCost = 2.00;
      final total = subtotal + shippingCost;

      // 2. Get Real User ID safely
      final authState = authBloc.state;
      final userId = authState is AuthAuthenticated ? authState.user.id : '';

      if (userId.isEmpty) {
        emit(const CheckoutFailure(message: "User not authenticated"));
        return;
      }

      // 3. Create Params directly (FIXED CRASH HERE)
      // We do NOT create OrderEntity here; we let the repository do that.
      final params = PlaceOrderParams(
        userId: userId,
        items: currentState.items,
        shippingAddress: currentState.selectedAddress!,
        paymentMethod: event.paymentMethod,
        isPaid: event.paymentMethod == 'KHQR',
        totalAmount: total,
      );

      // 4. Call UseCase with the correct params object
      final result = await _placeOrderUseCase(params);

      result.fold(
        (failure) => emit(CheckoutFailure(message: failure.message)),
        (successOrder) => emit(CheckoutSuccess(order: successOrder)),
      );
    }
  }

  double _calculateSubtotal(List<CartItemEntity> items) {
    return items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  }
}