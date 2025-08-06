import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:vibebuy/core/errors/exceptions.dart';
import 'package:vibebuy/features/checkout/data/models/address_model.dart';
import 'package:vibebuy/features/checkout/data/models/order_model.dart';

abstract class ProfileRemoteDataSource {
  Future<List<AddressModel>> getUserAddresses(String userId);
  Future<void> addAddress(String userId, AddressModel address);
  Future<void> updateAddress(String userId, AddressModel address);
  Future<void> deleteAddress(String userId, String addressId);
  Future<List<OrderModel>> getOrderHistory(String userId);
  Future<OrderModel> getOrderDetail(String orderId, String userId);
  Future<String> uploadProfilePicture({required String userId, required File imageFile});
  Future<void> updateUserProfile({required String userId, required String name, required String email, String? photoUrl});
  Future<void> cancelOrder({required String userId, required String orderId});
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;
  final FirebaseAuth auth;

  ProfileRemoteDataSourceImpl({required this.firestore, required this.storage, required this.auth,});
  CollectionReference _userCollection() => firestore.collection('users');

  @override
  Future<String> uploadProfilePicture({required String userId, required File imageFile}) async {
    try {
      final ref = storage.ref().child('profile_pictures').child(userId);
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      throw ServerException( 'Failed to upload profile picture.');
    }
  }

  @override
  Future<void> updateUserProfile({required String userId, required String name, required String email, String? photoUrl}) async {
    try {
      final currentUser = auth.currentUser;
      if (currentUser == null) throw AuthException( "User not found");

      if (currentUser.email != email) {
        await currentUser.verifyBeforeUpdateEmail(email);
      }
      await currentUser.updateDisplayName(name);
      if (photoUrl != null) {
        await currentUser.updatePhotoURL(photoUrl);
      }

      final Map<String, dynamic> dataToUpdate = {'name': name, 'email': email};
      if (photoUrl != null) {
        dataToUpdate['photoUrl'] = photoUrl;
      }
      await firestore.collection('users').doc(userId).set(dataToUpdate, SetOptions(merge: true));
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? "An authentication error occurred.");
    } catch (e) {
      throw ServerException('Failed to update user profile.');
    }
  }
  
  CollectionReference<Map<String, dynamic>> _addressCollection(String userId) => firestore.collection('users').doc(userId).collection('addresses');
  Future<void> _updateUserAddressesArray(String userId) async {
    final addressesSnapshot = await _addressCollection(userId).get();
    final addressesList = addressesSnapshot.docs.map((doc) => doc.data()).toList();
    await firestore.collection('users').doc(userId).set({'shippingAddresses': addressesList}, SetOptions(merge: true));
  }
  @override
  Future<void> addAddress(String userId, AddressModel address) async {
    try {
      final docRef = _addressCollection(userId).doc();
      final newAddress = AddressModel(id: docRef.id, fullName: address.fullName, addressLine1: address.addressLine1, city: address.city, state: address.state, postalCode: address.postalCode, country: address.country, phoneNumber: address.phoneNumber);
      await docRef.set(newAddress.toMap());
      await _updateUserAddressesArray(userId);
    } catch (e) { throw ServerException('Failed to add address.'); }
  }
  @override
  Future<void> updateAddress(String userId, AddressModel address) async {
    try {
      await _addressCollection(userId).doc(address.id).update(address.toMap());
      await _updateUserAddressesArray(userId);
    } catch (e) { throw ServerException('Failed to update address.'); }
  }
  @override
  Future<void> deleteAddress(String userId, String addressId) async {
    try {
      await _addressCollection(userId).doc(addressId).delete();
      await _updateUserAddressesArray(userId);
    } catch (e) { throw ServerException('Failed to delete address.'); }
  }
  @override
  Future<List<AddressModel>> getUserAddresses(String userId) async {
    try {
      final snapshot = await _addressCollection(userId).get();
      return snapshot.docs.map((doc) => AddressModel.fromMap(doc.id as Map<String, dynamic>, doc.data() as String)).toList();
    } catch (e) { throw ServerException('Failed to fetch addresses.'); }
  }
  @override
  Future<List<OrderModel>> getOrderHistory(String userId) async {
    try {
      final snapshot = await _userCollection().doc(userId).collection('orders').orderBy('createdAt', descending: true).get();
      return snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();
    } catch (e) {
      throw ServerException('Failed to fetch order history.');
    }
  }
  @override
  Future<OrderModel> getOrderDetail(String orderId, String userId) async {
    try {
      final docSnapshot = await _userCollection().doc(userId).collection('orders').doc(orderId).get();
      if (!docSnapshot.exists) { throw ServerException('Order not found.'); }
      return OrderModel.fromMap(docSnapshot.data()!, docSnapshot.id);
    } catch (e) {
      throw ServerException('Failed to fetch order details.');
    }
  }
  @override
  Future<void> cancelOrder({required String userId, required String orderId}) async {
    try {
      await _userCollection()
          .doc(userId)
          .collection('orders')
          .doc(orderId)
          .update({'status': 'Cancelled'}); // Update the status field
    } catch (e) {
      throw ServerException('Failed to cancel order.');
    }
  }
}