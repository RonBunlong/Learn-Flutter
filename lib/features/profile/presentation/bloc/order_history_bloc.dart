import 'package:bloc/bloc.dart';
import 'package:vibebuy/features/profile/domain/usecases/cancel_order_usecase.dart';
import 'package:vibebuy/features/profile/domain/usecases/get_order_history_usecase.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_history_event.dart';
import 'package:vibebuy/features/profile/presentation/bloc/order_history_state.dart';

class OrderHistoryBloc extends Bloc<OrderHistoryEvent, OrderHistoryState> {
  final GetOrderHistoryUseCase _getOrderHistoryUseCase;
  final CancelOrderUseCase _cancelOrderUseCase;

  OrderHistoryBloc({
    required GetOrderHistoryUseCase getOrderHistoryUseCase,
    required CancelOrderUseCase cancelOrderUseCase,
  })  : _getOrderHistoryUseCase = getOrderHistoryUseCase,
        _cancelOrderUseCase = cancelOrderUseCase,
        super(OrderHistoryInitial()) {
    on<FetchOrderHistory>(_onFetchOrderHistory);
    on<CancelOrderRequested>(_onCancelOrderRequested);
  }

  Future<void> _onFetchOrderHistory(
    FetchOrderHistory event,
    Emitter<OrderHistoryState> emit,
  ) async {
    emit(OrderHistoryLoading());
    final result = await _getOrderHistoryUseCase(GetOrderHistoryParams(userId: event.userId));
    result.fold(
      (failure) => emit(OrderHistoryError(message: failure.message)),
      (orders) => emit(OrderHistoryLoaded(orders: orders)),
    );
  }

  // ignore: unused_element
  Future<void> _onCancelOrderRequested(
    CancelOrderRequested event,
    Emitter<OrderHistoryState> emit,
  ) async {
    final result = await _cancelOrderUseCase(
      CancelOrderParams(userId: event.userId, orderId: event.orderId),
    );

    result.fold(
      (failure) => emit(OrderHistoryError(message: failure.message)),
      (_) => add(FetchOrderHistory(userId: event.userId)),
    );
  }
}
