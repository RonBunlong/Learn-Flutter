import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/features/checkout/data/models/address_model.dart';

abstract class AddressRemoteDataSource {
  Future<List<AddressModel>> getAddresses(String userId);
  Future<void> addAddress(String userId, AddressModel address);
  Future<void> updateAddress(String userId, AddressModel address);
  Future<void> deleteAddress(String userId, String addressId);
}

class AddressRemoteDataSourceImpl implements AddressRemoteDataSource {
  final FirebaseFirestore firestore;
  AddressRemoteDataSourceImpl({required this.firestore});

  CollectionReference _addressCollection(String userId) =>
      firestore.collection('users').doc(userId).collection('addresses');

  @override
  Future<List<AddressModel>> getAddresses(String userId) async {
    try {
      final snapshot = await _addressCollection(userId).get();
      return snapshot.docs.map((doc) => AddressModel.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch addresses.');
    }
  }

  @override
  Future<void> addAddress(String userId, AddressModel address) async {
    try {
      await _addressCollection(userId).add(address.toMap());
    } catch (e) {
      throw ServerException('Failed to add address.');
    }
  }

  @override
  Future<void> updateAddress(String userId, AddressModel address) async {
    try {
      await _addressCollection(userId).doc(address.id).update(address.toMap());
    } catch (e) {
      throw ServerException('Failed to update address.');
    }
  }

  @override
  Future<void> deleteAddress(String userId, String addressId) async {
    try {
      await _addressCollection(userId).doc(addressId).delete();
    } catch (e) {
      throw ServerException('Failed to delete address.');
    }
  }
}