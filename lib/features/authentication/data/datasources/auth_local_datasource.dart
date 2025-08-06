import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibebuy/core/errors/exceptions.dart';

/// Abstract interface for authentication local data source.
/// Defines the contract for caching authentication data.
abstract class AuthLocalDataSource {
  Future<void> cacheUserToken(String token);
  Future<String?> getUserToken();
  Future<void> clearUserToken();
}

/// Implementation of [AuthLocalDataSource] using [SharedPreferences].
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _sharedPreferences;
  static const String _userTokenKey = 'USER_TOKEN';

  AuthLocalDataSourceImpl({required SharedPreferences sharedPreferences})
      : _sharedPreferences = sharedPreferences;

  @override
  Future<void> cacheUserToken(String token) async {
    try {
      await _sharedPreferences.setString(_userTokenKey, token);
    } catch (e) {
      throw CacheException('Failed to cache user token.');
    }
  }

  @override
  Future<String?> getUserToken() async {
    try {
      return _sharedPreferences.getString(_userTokenKey);
    } catch (e) {
      throw CacheException('Failed to retrieve user token.');
    }
  }

  @override
  Future<void> clearUserToken() async {
    try {
      await _sharedPreferences.remove(_userTokenKey);
    } catch (e) {
      throw CacheException('Failed to clear user token.');
    }
  }
}
