import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/core/usecases/usecase.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';

// --- AddAddressUseCase ---
class AddAddressUseCase implements UseCase<void, AddAddressParams> {
  final ProfileRepository repository;
  AddAddressUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(AddAddressParams params) async {
    return await repository.addAddress(params.userId, params.address);
  }
}
class AddAddressParams extends Equatable {
  final String userId;
  final AddressEntity address;
  const AddAddressParams({required this.userId, required this.address});
  @override
  List<Object> get props => [userId, address];
}

// --- UpdateAddressUseCase ---
class UpdateAddressUseCase implements UseCase<void, UpdateAddressParams> {
  final ProfileRepository repository;
  UpdateAddressUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(UpdateAddressParams params) async {
    return await repository.updateAddress(params.userId, params.address);
  }
}
class UpdateAddressParams extends Equatable {
  final String userId;
  final AddressEntity address;
  const UpdateAddressParams({required this.userId, required this.address});
  @override
  List<Object> get props => [userId, address];
}

// --- DeleteAddressUseCase ---
class DeleteAddressUseCase implements UseCase<void, DeleteAddressParams> {
  final ProfileRepository repository;
  DeleteAddressUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(DeleteAddressParams params) async {
    return await repository.deleteAddress(params.userId, params.addressId);
  }
}
class DeleteAddressParams extends Equatable {
  final String userId;
  final String addressId;
  const DeleteAddressParams({required this.userId, required this.addressId});
  @override
  List<Object> get props => [userId, addressId];
}

// --- GetUserAddressesUseCase ---
class GetUserAddressesUseCase implements UseCase<List<AddressEntity>, GetUserAddressesParams> {
  final ProfileRepository repository;
  GetUserAddressesUseCase(this.repository);
  @override
  Future<Either<Failure, List<AddressEntity>>> call(GetUserAddressesParams params) async {
    return await repository.getUserAddresses(params.userId);
  }
}
class GetUserAddressesParams extends Equatable {
  final String userId;
  const GetUserAddressesParams({required this.userId});
  @override
  List<Object> get props => [userId];
}

// --- GetOrderHistoryUseCase ---

class GetOrderHistoryParams extends Equatable {
  final String userId;
  const GetOrderHistoryParams({required this.userId});
  @override
  List<Object> get props => [userId];
}
