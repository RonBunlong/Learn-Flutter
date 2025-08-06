import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';

@immutable
abstract class AddressEvent extends Equatable {
  const AddressEvent();
  @override
  List<Object> get props => [];
}

class LoadAddresses extends AddressEvent {
  final String userId;
  const LoadAddresses({required this.userId});
  @override
  List<Object> get props => [userId];
}

class AddAddress extends AddressEvent {
  final String userId;
  final AddressEntity address;
  const AddAddress({required this.userId, required this.address});
  @override
  List<Object> get props => [userId, address];
}

class UpdateAddress extends AddressEvent {
  final String userId;
  final AddressEntity address;
  const UpdateAddress({required this.userId, required this.address});
  @override
  List<Object> get props => [userId, address];
}

class DeleteAddress extends AddressEvent {
  final String userId;
  final String addressId;
  const DeleteAddress({required this.userId, required this.addressId});
  @override
  List<Object> get props => [userId, addressId];
}
