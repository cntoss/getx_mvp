import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:getx_mvp_template/core/constants/storage_keys.dart';

/// Secure storage for tokens and the signed-in user.
class Preferences {
  Preferences(this._storage);

  final FlutterSecureStorage _storage;

  Future<String?> getAccessToken() =>
      _storage.read(key: StorageKeys.accessToken);

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: StorageKeys.accessToken, value: token);

  Future<String?> getRefreshToken() =>
      _storage.read(key: StorageKeys.refreshToken);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: StorageKeys.refreshToken, value: token);

  Future<String?> getUserModel() => _storage.read(key: StorageKeys.userModel);

  Future<void> saveUserModel(String json) =>
      _storage.write(key: StorageKeys.userModel, value: json);

  Future<void> clearSessionData() async {
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.refreshToken);
    await _storage.delete(key: StorageKeys.userModel);
  }
}
