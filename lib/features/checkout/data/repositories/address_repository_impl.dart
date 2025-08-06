import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/checkout/data/datasources/address_remote_datasource.dart';
import 'package:vibebuy/features/checkout/data/models/address_model.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/repositories/address_repository.dart';

class AddressRepositoryImpl implements AddressRepository {
  final AddressRemoteDataSource remoteDataSource;
  AddressRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<AddressEntity>>> getAddresses(String userId) async {
    try {
      final addresses = await remoteDataSource.getAddresses(userId);
      return Right(addresses);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> addAddress(String userId, AddressEntity address) async {
    try {
      final addressModel = AddressModel.fromEntity(address);
      await remoteDataSource.addAddress(userId, addressModel);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> updateAddress(String userId, AddressEntity address) async {
    try {
      final addressModel = AddressModel.fromEntity(address);
      await remoteDataSource.updateAddress(userId, addressModel);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAddress(String userId, String addressId) async {
    try {
      await remoteDataSource.deleteAddress(userId, addressId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
