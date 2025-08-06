import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Represents a user's shipping address in the domain layer.
@immutable
class AddressEntity extends Equatable {
  final String id;
  final String fullName;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final String phoneNumber;

  const AddressEntity({
    required this.id,
    required this.fullName,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [id, fullName, addressLine1, addressLine2, city, state, postalCode, country, phoneNumber];
}
