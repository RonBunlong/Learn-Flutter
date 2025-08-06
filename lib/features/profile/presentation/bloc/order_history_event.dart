// part of 'order_history_bloc.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

@immutable
abstract class OrderHistoryEvent extends Equatable {
  const OrderHistoryEvent();
  @override
  List<Object> get props => [];
}

class FetchOrderHistory extends OrderHistoryEvent {
  final String userId;
  const FetchOrderHistory({required this.userId});
  @override
  List<Object> get props => [userId];
}

class CancelOrderRequested extends OrderHistoryEvent {
  final String userId;
  final String orderId;
  const CancelOrderRequested({required this.userId, required this.orderId});
  @override
  List<Object> get props => [userId, orderId];
}

