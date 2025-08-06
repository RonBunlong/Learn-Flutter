import 'package:bloc/bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_state.dart';
import 'package:vibebuy/features/checkout/domain/usecases/place_order_usecase.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_event.dart';
import 'package:vibebuy/features/checkout/presentation/bloc/checkout_state.dart';

// part 'checkout_event.dart';
// part 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final PlaceOrderUseCase _placeOrderUseCase;
  final AuthBloc _authBloc; // THE FIX: Add a dependency on AuthBloc

  CheckoutBloc({
    required PlaceOrderUseCase placeOrderUseCase,
    required AuthBloc authBloc, // THE FIX: Accept the AuthBloc
  })  : _placeOrderUseCase = placeOrderUseCase,
        _authBloc = authBloc,
        super(CheckoutInitial()) {
    on<CheckoutStarted>(_onCheckoutStarted);
    on<ShippingAddressSelected>(_onShippingAddressSelected);
    on<OrderPlaced>(_onOrderPlaced);
  }

  void _onCheckoutStarted(CheckoutStarted event, Emitter<CheckoutState> emit) {
    emit(CheckoutInProgress(items: event.items));
  }

  void _onShippingAddressSelected(ShippingAddressSelected event, Emitter<CheckoutState> emit) {
    if (state is CheckoutInProgress) {
      final currentState = state as CheckoutInProgress;
      emit(CheckoutInProgress(
        items: currentState.items,
        selectedAddress: event.address,
      ));
    }
  }

  Future<void> _onOrderPlaced(OrderPlaced event, Emitter<CheckoutState> emit) async {
    if (state is CheckoutInProgress) {
      final currentState = state as CheckoutInProgress;
      final authState = _authBloc.state; // Get the current authentication state

      if (authState is! AuthAuthenticated) {
        emit(const CheckoutFailure(message: 'User is not authenticated.'));
        return;
      }
      
      final selectedAddress = currentState.selectedAddress;
      if (selectedAddress == null) {
        emit(const CheckoutFailure(message: 'Please select a shipping address.'));
        emit(currentState); 
        return;
      }

      emit(CheckoutLoading());

      // THE FIX: Use the real user ID from the authenticated state
      final realUserId = authState.user.id;

      final result = await _placeOrderUseCase(
        PlaceOrderParams(
          userId: realUserId,
          items: currentState.items,
          shippingAddress: selectedAddress,
        ),
      );

      result.fold(
        (failure) => emit(CheckoutFailure(message: failure.message)),
        (order) => emit(CheckoutSuccess(order: order)),
      );
    }
  }
}