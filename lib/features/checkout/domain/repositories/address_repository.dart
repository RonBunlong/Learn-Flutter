import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';

abstract class AddressRepository {
  Future<Either<Failure, List<AddressEntity>>> getAddresses(String userId);
  Future<Either<Failure, void>> addAddress(String userId, AddressEntity address);
  Future<Either<Failure, void>> updateAddress(String userId, AddressEntity address);
  Future<Either<Failure, void>> deleteAddress(String userId, String addressId);
}