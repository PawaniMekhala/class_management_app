import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Institute-level tokens (existing methods).
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  Future<String?> getAccessToken() async {
    return _storage.read(key: 'access_token');
  }

  Future<String?> getRefreshToken() async {
    return _storage.read(key: 'refresh_token');
  }

  // Account-level tokens, kept for switching institutes.
  Future<void> saveAccountTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: 'account_access_token', value: accessToken);

    await _storage.write(key: 'account_refresh_token', value: refreshToken);
  }

  Future<String?> getAccountAccessToken() async {
    return _storage.read(key: 'account_access_token');
  }

  Future<String?> getAccountRefreshToken() async {
    return _storage.read(key: 'account_refresh_token');
  }

  // Clear all authentication tokens on logout.
  Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'account_access_token');
    await _storage.delete(key: 'account_refresh_token');
  }
}
