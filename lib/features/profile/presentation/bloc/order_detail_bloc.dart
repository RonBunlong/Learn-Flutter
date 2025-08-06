import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/profile/domain/usecases/get_order_detail_usecase.dart';

class OrderDetailBloc extends Bloc<OrderDetailEvent, OrderDetailState> {
  final GetOrderDetailUseCase _getOrderDetailUseCase;

  OrderDetailBloc({required GetOrderDetailUseCase getOrderDetailUseCase})
      : _getOrderDetailUseCase = getOrderDetailUseCase,
        super(OrderDetailInitial()) {
    on<FetchOrderDetail>(_onFetchOrderDetail);
  }

  Future<void> _onFetchOrderDetail(
    FetchOrderDetail event,
    Emitter<OrderDetailState> emit,
  ) async {
    emit(OrderDetailLoading());
    // --- FIX: Pass the complete params object with both IDs ---
    final result = await _getOrderDetailUseCase(
        GetOrderDetailParams(orderId: event.orderId, userId: event.userId));
    result.fold(
      (failure) => emit(OrderDetailError(message: failure.message)),
      (order) => emit(OrderDetailLoaded(order: order)),
    );
  }
}


// --- Event Definitions ---
@immutable
abstract class OrderDetailEvent extends Equatable {
  const OrderDetailEvent();
  @override
  List<Object> get props => [];
}

class FetchOrderDetail extends OrderDetailEvent {
  final String orderId;
  final String userId;
  const FetchOrderDetail({required this.orderId, required this.userId});
  @override
  List<Object> get props => [orderId, userId];
}

// --- State Definitions ---
@immutable
abstract class OrderDetailState extends Equatable {
  const OrderDetailState();
  @override
  List<Object> get props => [];
}

class OrderDetailInitial extends OrderDetailState {}

class OrderDetailLoading extends OrderDetailState {}

class OrderDetailLoaded extends OrderDetailState {
  final OrderEntity order;
  const OrderDetailLoaded({required this.order});
  @override
  List<Object> get props => [order];
}

class OrderDetailError extends OrderDetailState {
  final String message;
  const OrderDetailError({required this.message});
  @override
  List<Object> get props => [message];
}
