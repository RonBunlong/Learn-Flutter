import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';

@immutable
abstract class AddressState extends Equatable {
  const AddressState();
  @override
  List<Object> get props => [];
}

class AddressInitial extends AddressState {}

class AddressLoading extends AddressState {}

class AddressLoaded extends AddressState {
  final List<AddressEntity> addresses;
  const AddressLoaded({required this.addresses});
  @override
  List<Object> get props => [addresses];
}

// A state to signify a successful add, update, or delete operation
class AddressOperationSuccess extends AddressState {}

class AddressFailure extends AddressState {
  final String message;
  const AddressFailure({required this.message});
  @override
  List<Object> get props => [message];
}

class AddressError extends AddressState {
  final String message;
  const AddressError({required this.message});
  @override
  List<Object> get props => [message];
}