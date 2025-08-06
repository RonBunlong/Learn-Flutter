// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:vibebuy/core/errors/exceptions.dart';
// import 'package:vibebuy/features/cart/data/models/cart_item_model.dart';

// /// Abstract interface for the cart local data source.
// abstract class CartLocalDataSource {
//   Future<List<CartItemModel>> getCartItems();
//   Future<void> saveCartItems(List<CartItemModel> items);
// }

// /// Implementation of [CartLocalDataSource] using [SharedPreferences].
// class CartLocalDataSourceImpl implements CartLocalDataSource {
//   final SharedPreferences sharedPreferences;
//   static const String _cartItemsKey = 'CART_ITEMS';

//   CartLocalDataSourceImpl({required this.sharedPreferences});

//   @override
//   Future<List<CartItemModel>> getCartItems() async {
//     final mapString = sharedPreferences.getString(_cartItemsKey);
//     if (mapString != null) {
//       try {
//         final List<dynamic> mapList = json.decode(mapString);
//         return mapList.map((jsonItem) {
//           final mapItem = Map<String, dynamic>.from(jsonItem);
//           final id = mapItem['id'];
//           return CartItemModel.fromMap(id, mapItem as String);
//         }).toList();
//       } catch (e) {
//         throw CacheException('Failed to parse cart items.');
//       }
//     } else {
//       return [];
//     }
//   }

//   @override
//   Future<void> saveCartItems(List<CartItemModel> items) async {
//     try {
//       final List<Map<String, dynamic>> jsonList =
//           items.map((item) => item.toMap()).toList();
//       await sharedPreferences.setString(_cartItemsKey, json.encode(jsonList));
//     } catch (e) {
//       throw CacheException('Failed to save cart items.');
//     }
//   }
// }
