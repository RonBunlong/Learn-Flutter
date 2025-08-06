import 'package:dartz/dartz.dart';
import 'package:vibebuy/core/errors/failures.dart';
import 'package:vibebuy/features/checkout/domain/entities/address.dart';
import 'package:vibebuy/features/checkout/domain/entities/order.dart';
import 'dart:io';

abstract class ProfileRepository {
  Future<Either<Failure, List<AddressEntity>>> getUserAddresses(String userId);
  Future<Either<Failure, void>> addAddress(String userId, AddressEntity address);
  Future<Either<Failure, void>> updateAddress(String userId, AddressEntity address);
  Future<Either<Failure, void>> deleteAddress(String userId, String addressId);
  Future<Either<Failure, List<OrderEntity>>> getOrderHistory(String userId);
  Future<Either<Failure, OrderEntity>> getOrderDetail(String orderId, String userId);
  Future<Either<Failure, String>> uploadProfilePicture({required String userId, required File imageFile});
  Future<Either<Failure, void>> updateUserProfile({required String userId, required String name, required String email, String? photoUrl});
  Future<Either<Failure, void>> cancelOrder({required String userId, required String orderId});
}