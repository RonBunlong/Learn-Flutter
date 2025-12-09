import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibebuy/core/network/network_info.dart';
import 'package:vibebuy/features/authentication/data/datasources/auth_local_datasource.dart';
import 'package:vibebuy/features/authentication/di/auth_injection.dart';
import 'package:vibebuy/features/cart/di/cart_injection.dart';
import 'package:vibebuy/features/checkout/di/address_injection.dart';
import 'package:vibebuy/features/checkout/di/checkout_injection.dart';
import 'package:vibebuy/features/favorite/di/favorite_injection.dart';
import 'package:vibebuy/features/message/di/chat_injection.dart';
import 'package:vibebuy/features/products/di/product_injection.dart';
import 'package:vibebuy/features/profile/di/profile_injection.dart';
import 'package:vibebuy/features/settings/di/settings_injection.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  final prefs = await SharedPreferences.getInstance();

  sl.registerLazySingleton(() => prefs);
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
  sl.registerLazySingleton(() => GoogleSignIn());
  sl.registerLazySingleton(() => FacebookAuth.instance);
  sl.registerLazySingleton(() => Connectivity());

  sl.registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sharedPreferences: sl()));
  sl.registerLazySingleton<NetworkInfo>(
      () => NetworkInfoImpl(sl<Connectivity>()));

  if (!sl.isRegistered<http.Client>()) {
    sl.registerLazySingleton(() => http.Client());
  }

  if (!sl.isRegistered<FlutterSecureStorage>()) {
    sl.registerLazySingleton(() => const FlutterSecureStorage());
  }

  initAuthFeature();
  initProductFeature();
  initCartFeature();
  initFavoriteFeature();
  initAddressFeature();
  initCheckoutFeature();
  initProfileFeature();
  initSettingsFeature();
  initChatFeature();
}
