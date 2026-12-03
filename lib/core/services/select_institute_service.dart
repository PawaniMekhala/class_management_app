import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/select_institute_response_model.dart';
import '../../models/institute_model.dart';

class SelectInstituteService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<InstituteModel>> getMyInstitutes() async {
    try {
      // final accessToken = await _tokenStorage.getAccessToken();
      final accessToken = await _tokenStorage.getAccountAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Login session missing. Please sign in again.');
      }

      final response = await http
          .get(
            Uri.parse(ApiConfig.myInstitutes),
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== MY INSTITUTES API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load institutes.',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic>) {
        throw Exception('Institute response data is missing.');
      }

      final instituteData = wrapper['data'];

      if (instituteData is! List) {
        throw Exception('Invalid institute list.');
      }

      return instituteData.asMap().entries.map((entry) {
        final json = Map<String, dynamic>.from(entry.value as Map);

        return InstituteModel.fromJson(json, localId: entry.key + 1);
      }).toList();
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Request timed out. Please try again.');
    } on FormatException {
      throw Exception('Invalid JSON response from the server.');
    }
  }

  Future<SelectInstituteResponseModel> selectInstitute({
    required String instituteId,
    required String accessType,
  }) async {
    try {
      // Get tokens saved during login
      final accessToken = await _tokenStorage.getAccountAccessToken();
      final refreshToken = await _tokenStorage.getAccountRefreshToken();

      if (accessToken == null || refreshToken == null) {
        throw Exception('Your login session is missing. Please sign in again.');
      }

      // Call Select Institute API
      final response = await http
          .post(
            Uri.parse(ApiConfig.selectInstitute),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
            body: jsonEncode({
              'instituteId': instituteId,
              'accessType': accessType,
              'refreshToken': refreshToken,
            }),
          )
          .timeout(const Duration(seconds: 30));

      // Safe debug logs
      debugPrint('========== SELECT INSTITUTE API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');

      //Decode response
      final Map<String, dynamic> responseJson;

      try {
        responseJson = jsonDecode(response.body) as Map<String, dynamic>;
      } on FormatException {
        throw Exception('Invalid server response.');
      } on TypeError {
        throw Exception('Unexpected server response.');
      }

      // Check API success
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          responseJson['isSuccess'] != true) {
        final message =
            responseJson['message']?.toString() ??
            'Unable to select institute.';

        debugPrint('Select Institute failed: $message');

        throw Exception(message);
      }

      // Extract data
      final wrapper = responseJson['data'];

      if (wrapper is! Map<String, dynamic>) {
        throw Exception('Response data is missing.');
      }

      final data = wrapper['data'];

      if (data is! Map<String, dynamic>) {
        throw Exception('Institute session data is missing.');
      }

      final result = SelectInstituteResponseModel.fromJson(data);

      if (result.accessToken.isEmpty || result.refreshToken.isEmpty) {
        throw Exception('Institute authentication tokens are missing.');
      }

      //Replace account-level tokens with institute-level tokens
      await _tokenStorage.saveTokens(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
      );

      debugPrint('Institute selection successful');
      debugPrint('Institute-level tokens saved securely');

      return result;
    } on SocketException {
      throw Exception(
        'Unable to connect to the server. Check your internet connection.',
      );
    } on TimeoutException {
      throw Exception('The request timed out. Please try again.');
    }
  }
}
