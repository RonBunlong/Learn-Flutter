import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/checkout/data/models/address_model.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'package:vibebuy/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:vibebuy/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  ProfileRepositoryImpl({required this.remoteDataSource, required FirebaseStorage firebaseStorage});

  @override
  Future<Either<Failure, String>> uploadProfilePicture({required String userId, required File imageFile}) async {
    try {
      final downloadUrl = await remoteDataSource.uploadProfilePicture(userId: userId, imageFile: imageFile);
      return Right(downloadUrl);
    } on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, void>> updateUserProfile({required String userId, required String name, required String email, String? photoUrl}) async {
    try {
      await remoteDataSource.updateUserProfile(userId: userId, name: name, email: email, photoUrl: photoUrl);
      return const Right(null);
    } on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }

  @override
  Future<Either<Failure, void>> addAddress(String userId, AddressEntity address) async {
    try {
      final addressModel = AddressModel(id: address.id, fullName: address.fullName, addressLine1: address.addressLine1, city: address.city, state: address.state, postalCode: address.postalCode, country: address.country, phoneNumber: address.phoneNumber);
      await remoteDataSource.addAddress(userId, addressModel);
      return const Right(null);
    } on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }
  @override
  Future<Either<Failure, void>> updateAddress(String userId, AddressEntity address) async {
    try {
      final addressModel = AddressModel(id: address.id, fullName: address.fullName, addressLine1: address.addressLine1, city: address.city, state: address.state, postalCode: address.postalCode, country: address.country, phoneNumber: address.phoneNumber);
      await remoteDataSource.updateAddress(userId, addressModel);
      return const Right(null);
    } on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }
  @override
  Future<Either<Failure, void>> deleteAddress(String userId, String addressId) async {
    try {
      await remoteDataSource.deleteAddress(userId, addressId);
      return const Right(null);
    } on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }
  @override
  Future<Either<Failure, List<AddressEntity>>> getUserAddresses(String userId) async {
    try {
      final addresses = await remoteDataSource.getUserAddresses(userId);
      return Right(addresses);
    } on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }
  @override
  Future<Either<Failure, List<OrderEntity>>> getOrderHistory(String userId) async {
    try {
      final orders = await remoteDataSource.getOrderHistory(userId);
      return Right(orders);
    } on ServerException catch (e) { return Left(ServerFailure(e.message)); }
  }
  @override
  Future<Either<Failure, OrderEntity>> getOrderDetail(String orderId, String userId) async {
    try {
      final order = await remoteDataSource.getOrderDetail(orderId, userId);
      return Right(order);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
  
   @override
  Future<Either<Failure, void>> cancelOrder({required String userId, required String orderId}) async {
    try {
      await remoteDataSource.cancelOrder(userId: userId, orderId: orderId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}