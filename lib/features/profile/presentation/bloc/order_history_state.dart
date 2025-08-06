// part of 'order_history_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';

@immutable
abstract class OrderHistoryState extends Equatable {
  const OrderHistoryState();
  @override
  List<Object> get props => [];
}

class OrderHistoryInitial extends OrderHistoryState {}

class OrderHistoryLoading extends OrderHistoryState {}

class OrderHistoryLoaded extends OrderHistoryState {
  final List<OrderEntity> orders;
  const OrderHistoryLoaded({required this.orders});
  @override
  List<Object> get props => [orders];
}

class OrderHistoryError extends OrderHistoryState {
  final String message;
  const OrderHistoryError({required this.message});
  @override
  List<Object> get props => [message];
}
