import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';

class LogoutService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<void> logout() async {
    try {
      final accessToken = await _tokenStorage.getAccessToken();
      final refreshToken = await _tokenStorage.getRefreshToken();

      if (refreshToken != null && refreshToken.isNotEmpty) {
        final response = await http
            .post(
              Uri.parse(ApiConfig.logout),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                if (accessToken != null && accessToken.isNotEmpty)
                  'Authorization': 'Bearer $accessToken',
              },
              body: jsonEncode({'refreshToken': refreshToken}),
            )
            .timeout(const Duration(seconds: 30));

        debugPrint('========== LOGOUT API ==========');
        debugPrint('HTTP Status: ${response.statusCode}');

        final decoded = jsonDecode(response.body);

        if (decoded is! Map<String, dynamic> ||
            response.statusCode < 200 ||
            response.statusCode >= 300 ||
            decoded['isSuccess'] != true) {
          throw Exception('Server logout failed.');
        }

        debugPrint('Logout API successful');
      }
    } on SocketException {
      debugPrint('Logout API: Network connection failed.');
    } on TimeoutException {
      debugPrint('Logout API: Request timed out.');
    } catch (error) {
      debugPrint('Logout API error: $error');
    } finally {
      // Always clear local authentication.
      await _tokenStorage.clearTokens();
      debugPrint('Local authentication tokens cleared.');
    }
  }
}
