import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/repositories/address_repository.dart';

// Get Addresses
class GetAddressesUseCase implements UseCase<List<AddressEntity>, String> {
  final AddressRepository repository;
  GetAddressesUseCase(this.repository);
  @override
  Future<Either<Failure, List<AddressEntity>>> call(String params) => repository.getAddresses(params);
}

// Add Address
class AddAddressUseCase implements UseCase<void, AddAddressParams> {
  final AddressRepository repository;
  AddAddressUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(AddAddressParams params) => repository.addAddress(params.userId, params.address);
}

// Update Address
class UpdateAddressUseCase implements UseCase<void, UpdateAddressParams> {
  final AddressRepository repository;
  UpdateAddressUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(UpdateAddressParams params) => repository.updateAddress(params.userId, params.address);
}

// Delete Address
class DeleteAddressUseCase implements UseCase<void, DeleteAddressParams> {
  final AddressRepository repository;
  DeleteAddressUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(DeleteAddressParams params) => repository.deleteAddress(params.userId, params.addressId);
}


// --- Params Objects ---
class AddAddressParams extends Equatable {
  final String userId;
  final AddressEntity address;
  const AddAddressParams({required this.userId, required this.address});
  @override
  List<Object?> get props => [userId, address];
}

class UpdateAddressParams extends Equatable {
  final String userId;
  final AddressEntity address;
  const UpdateAddressParams({required this.userId, required this.address});
  @override
  List<Object?> get props => [userId, address];
}

class DeleteAddressParams extends Equatable {
  final String userId;
  final String addressId;
  const DeleteAddressParams({required this.userId, required this.addressId});
  @override
  List<Object?> get props => [userId, addressId];
}